#!/usr/bin/env bash
# Compile and run lightweight logic tests (no XCTest / Xcode required).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SDK="$(xcrun --show-sdk-path)"
ARCH="$(uname -m)"
OUT="${ROOT}/build/systom-shot-tests"
mkdir -p "${ROOT}/build"

echo "==> Compiling logic tests"
swiftc \
  -parse-as-library \
  -O \
  -target "${ARCH}-apple-macos14.0" \
  -sdk "$SDK" \
  -framework AppKit \
  -framework SwiftUI \
  -o "$OUT" \
  Tests/ShotLogicTests.swift \
  SystomShot/Models/CaptureFormat.swift \
  SystomShot/Models/CaptureMode.swift \
  SystomShot/Models/CaptureMetadata.swift \
  SystomShot/Models/CaptureFilename.swift \
  SystomShot/Services/ShotSettingsStore.swift

echo "==> Running logic tests"
"$OUT"
echo "==> Tests passed"
