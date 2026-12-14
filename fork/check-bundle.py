#!/usr/bin/env python3
"""Fails if a built Jarvis.app contains any of Coucou's protected files (LICENSE-ASSETS.md).

Compares by content (SHA-256): every sound and image of NotchBuddy/Resources/sounds and
NotchBuddy/Assets.xcassets against every file of the app bundle, and checks the bundle id.
Usage: check-bundle.py <Jarvis.app> <NotchBuddy dir>
"""
import hashlib, os, plistlib, sys

def digests(root, exts):
    out = {}
    for d, _, files in os.walk(root):
        for f in files:
            if f.lower().endswith(exts):
                p = os.path.join(d, f)
                out[hashlib.sha256(open(p, "rb").read()).hexdigest()] = p
    return out

def main(app, src):
    protected = {}
    protected.update(digests(os.path.join(src, "Resources", "sounds"), (".wav", ".mp3", ".m4a")))
    protected.update(digests(os.path.join(src, "Assets.xcassets"), (".png", ".jpg", ".pdf", ".svg")))
    found = [(p, protected[h]) for h, p in digests(app, (".wav", ".mp3", ".m4a", ".png", ".jpg", ".pdf", ".svg")).items() if h in protected]
    info = plistlib.load(open(os.path.join(app, "Contents", "Info.plist"), "rb"))
    errors = [f"protected asset in bundle: {a} (= {b})" for a, b in found]
    if info.get("CFBundleIdentifier") != "io.github.paulosxrgio.Jarvis":
        errors.append(f"unexpected bundle id {info.get('CFBundleIdentifier')}")
    if errors:
        sys.exit("\n".join(errors))
    print(f"check-bundle: OK ({len(protected)} protected files checked)", file=sys.stderr)

if __name__ == "__main__":
    main(*sys.argv[1:3])
