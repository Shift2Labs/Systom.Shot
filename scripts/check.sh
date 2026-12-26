#!/usr/bin/env bash
# Fast local/CI checks before packaging.
# Systom.Shot is a native Swift app (no package.json); this is the project "audit" gate.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "==> Source presence"
test -f SystomShot/SystomShotApp.swift
test -f SystomShot.xcodeproj/project.pbxproj
test -x scripts/package-dmg.sh
test -x scripts/build.sh
test -f SystomShot/Resources/AppIcon.icns
test -f SystomShot/Resources/AppIcon-1024.png

echo "==> Swift syntax / typecheck compile"
SDK="$(xcrun --show-sdk-path)"
ARCH="$(uname -m)"
OUT="${ROOT}/build/check-systom-shot"
mkdir -p "${ROOT}/build"
swiftc -parse-as-library \
  -typecheck \
  -target "${ARCH}-apple-macos14.0" \
  -sdk "$SDK" \
  -framework AppKit \
  -framework SwiftUI \
  SystomShot/SystomShotApp.swift \
  SystomShot/Models/*.swift \
  SystomShot/Services/*.swift \
  SystomShot/Views/*.swift
# typecheck produces no binary; touch a stamp for CI clarity
date > "${OUT}.stamp"

echo "==> Workflow action pins"
# Org reusable workflows may track @main (or a release tag). Third-party actions
# in caller workflows must be SHA-pinned (40-char hex). Also reject known
# Node-20-era majors if they reappear as floating tags.
if grep -E 'actions/checkout@v4|actions/upload-artifact@v4|softprops/action-gh-release@v2' \
  .github/workflows/*.yml; then
  echo "error: workflow still pins Node-20-era action majors" >&2
  exit 1
fi
while IFS= read -r line; do
  uses="$(printf '%s\n' "$line" | sed -E "s/^[[:space:]]*uses:[[:space:]]*['\"]?([^'\"#[:space:]]+).*/\1/")"
  case "$uses" in
    Shift2Labs/.github/.github/workflows/*|./*|docker://*)
      continue
      ;;
  esac
  if [[ "$uses" != *@* ]]; then
    echo "error: uses without ref: $uses" >&2
    exit 1
  fi
  ref="${uses##*@}"
  if ! [[ "$ref" =~ ^[0-9a-f]{40}$ ]]; then
    echo "error: third-party action not SHA-pinned to 40-char hex: $uses" >&2
    exit 1
  fi
done < <(grep -hE '^[[:space:]]*uses:' .github/workflows/*.yml || true)

echo "==> Logic tests"
./scripts/test.sh

echo "==> Checks passed"
