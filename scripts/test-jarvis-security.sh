#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/jarvis-security.XXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
S=NotchBuddy/Sources/Jarvis
swiftc -swift-version 6 $S/Brand.swift $S/Security/JarvisSensitiveContent.swift $S/Security/JarvisAuditLog.swift \
    $S/Security/JarvisNetworkPolicy.swift tests/JarvisSecurityTests.swift -o "$TEST_DIR/jarvis-security-tests"
"$TEST_DIR/jarvis-security-tests"
