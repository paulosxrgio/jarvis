#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/jarvis-displays.XXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
swiftc -swift-version 6 NotchBuddy/Sources/CoucouKit/IslandScreenGeometry.swift \
    NotchBuddy/Sources/Jarvis/JarvisDisplayProfiles.swift \
    tests/JarvisDisplayProfileTests.swift -o "$TEST_DIR/jarvis-displays-tests"
"$TEST_DIR/jarvis-displays-tests"
