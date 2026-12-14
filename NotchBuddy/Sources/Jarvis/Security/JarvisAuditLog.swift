import Foundation

// FORK: Jarvis Security — a local, append-only record of what Jarvis did that touches security
// (Foundation only; tests/JarvisSecurityTests.swift).
//
// What is recorded: agent permission decisions (always by a click), changes to other apps'
// settings files (with their backup), the hook socket, outgoing connections and the ones the
// network policy blocked, clipboard consent, permission changes. Never secrets: every detail
// goes through JarvisSensitiveContent.redacted and is cut to 200 characters. The file stays on
// this Mac (Application Support/Jarvis/audit.log, mode 0600) and is rotated at 1 MB.
final class JarvisAuditLog: @unchecked Sendable {
    static let shared = JarvisAuditLog()

    enum Category: String, Codable, Sendable, CaseIterable {
        case approval, settingsFile, hook, socket, network, clipboard, permission, process
    }

    struct Entry: Codable, Equatable, Sendable {
        let date: Date
        let category: Category
        let action: String
        let detail: String
    }

    static let maxBytes = 1_000_000
    private let queue = DispatchQueue(label: Brand.label("audit"))
    let fileURL: URL

    /// `directory` is overridable for tests.
    init(directory: URL? = nil) {
        let dir = directory ?? Brand.supportDirectory
        fileURL = dir.appendingPathComponent("audit.log")
    }

    /// Adds an entry (asynchronously, off the caller's thread).
    func record(_ category: Category, _ action: String, _ detail: String = "") {
        let entry = Entry(date: Date(), category: category, action: action,
                          detail: String(JarvisSensitiveContent.redacted(detail).prefix(200)))
        queue.async { self.append(entry) }
    }

    /// Waits for pending writes (tests, export).
    func flush() { queue.sync {} }

    private func append(_ entry: Entry) {
        let fm = FileManager.default
        try? fm.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        if let size = (try? fm.attributesOfItem(atPath: fileURL.path))?[.size] as? Int, size > Self.maxBytes {
            let old = fileURL.appendingPathExtension("1")
            try? fm.removeItem(at: old)
            try? fm.moveItem(at: fileURL, to: old)
        }
        guard var line = try? Self.encoder().encode(entry) else { return }
        line.append(0x0A)
        if !fm.fileExists(atPath: fileURL.path) {
            _ = fm.createFile(atPath: fileURL.path, contents: nil, attributes: [.posixPermissions: 0o600])
        }
        guard let handle = try? FileHandle(forWritingTo: fileURL) else { return }
        defer { try? handle.close() }
        _ = try? handle.seekToEnd()
        try? handle.write(contentsOf: line)
    }

    /// The newest entries first (at most `limit`).
    func recent(limit: Int = 200) -> [Entry] {
        queue.sync {
            guard let data = try? Data(contentsOf: fileURL) else { return [] }
            let lines = data.split(separator: 0x0A).suffix(limit)
            return Array(lines.compactMap { try? Self.decoder().decode(Entry.self, from: Data($0)) }.reversed())
        }
    }

    private static func encoder() -> JSONEncoder { let e = JSONEncoder(); e.dateEncodingStrategy = .iso8601; return e }
    private static func decoder() -> JSONDecoder { let d = JSONDecoder(); d.dateDecodingStrategy = .iso8601; return d }

    func clear() {
        queue.sync {
            try? FileManager.default.removeItem(at: fileURL)
            try? FileManager.default.removeItem(at: fileURL.appendingPathExtension("1"))
        }
    }
}
