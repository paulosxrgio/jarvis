#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/jarvis-wake.XXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
swiftc -swift-version 6 -D JARVIS NotchBuddy/Sources/App/Voice/WakePhrase.swift \
    tests/JarvisWakePhraseTests.swift -o "$TEST_DIR/jarvis-wake-tests"
"$TEST_DIR/jarvis-wake-tests"
