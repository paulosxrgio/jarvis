#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/jarvis-approach.XXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
swiftc -swift-version 6 NotchBuddy/Sources/Jarvis/Island/JarvisApproach.swift \
    tests/JarvisApproachTests.swift -o "$TEST_DIR/jarvis-approach-tests"
"$TEST_DIR/jarvis-approach-tests"
