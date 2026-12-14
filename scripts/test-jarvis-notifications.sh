#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/jarvis-notifications.XXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
swiftc -swift-version 6 -strict-concurrency=complete \
    NotchBuddy/Sources/Jarvis/Island/JarvisNotificationCore.swift \
    tests/JarvisNotificationTests.swift -o "$TEST_DIR/jarvis-notifications-tests"
"$TEST_DIR/jarvis-notifications-tests"
