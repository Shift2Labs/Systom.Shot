<p align="center">
  <img src="SystomShot/Resources/AppIcon-1024.png" width="128" height="128" alt="Systom.Shot icon" />
</p>

<h1 align="center">Systom.Shot</h1>

A tailored, fast macOS screenshot and quick-annotation utility. Part of the **Systom** suite alongside [Systom.IO](https://github.com/Shift2Labs/Systom.IO) (Finder alternative) and [Systom.Text](https://github.com/Shift2Labs/Systom.Text).

**Requirements:** macOS 14 or later.

## What’s in v0.1.0

This scaffold ships a polished starter window and menu bar status item:

- **Captures** tab — Region / Window / Full Screen actions plus a recent-captures gallery placeholder
- **Settings** tab — save location, PNG/JPEG default format, copy-to-clipboard toggle (`ShotSettingsStore`)
- Non-sandboxed AppKit / SwiftUI app ready for ScreenCaptureKit and global shortcuts
- Scripts + CI matching the Systom conventions (`swiftc` typecheck + logic tests, SwiftLint, Gitleaks)

Real ScreenCaptureKit capture and annotation land in later releases; capture buttons currently stage metadata so the UI and settings pipeline are ready to build on.

## Build from source

- macOS 14+
- Xcode 15+ (or Command Line Tools with a working `swiftc` / `xcodebuild`)

```bash
./scripts/check.sh          # typecheck + workflow pin guard + logic tests
./scripts/build.sh Debug    # build Systom.Shot.app (xcodebuild, swiftc fallback)
open "$(cat build/last-app-path.txt)"

./scripts/package-dmg.sh    # Release DMG → dist/Systom.Shot-0.1.0.dmg
```

Or open `SystomShot.xcodeproj` and run the **SystomShot** scheme (⌘R).

App Sandbox is **disabled** so Systom.Shot can use ScreenCaptureKit, global shortcuts, and write captures to any folder.

> Systom.Shot is a native Swift app (no `package.json`). `scripts/check.sh` is the local/CI audit gate.

## App icon

Master artwork lives at `SystomShot/Resources/AppIcon-1024.png`. On macOS, regenerate the asset catalog sizes and `.icns` with:

```bash
swift scripts/generate-icons.swift path/to/1024.png
```

## Bundle identity

| | |
|---|---|
| Product | `Systom.Shot` |
| Bundle ID | `com.shift2labs.systom.shot` |
| Version | `0.1.0` |

## Package a DMG

```bash
./scripts/package-dmg.sh
# → dist/Systom.Shot-0.1.0.dmg
```

Pushing a `v*` tag runs `.github/workflows/package.yml` (org reusable `swift-app-package`), builds the DMG, and attaches it to a GitHub Release with SBOM and checksums. Configure `APPLE_CERTIFICATE_*`, `APPLE_SIGNING_IDENTITY`, and `APPLE_NOTARY_*` secrets for Developer ID signing and notarization (optional while `require_signing` is false; ad-hoc builds still package).

## Suite

| App | Role |
|---|---|
| [Systom](https://github.com/Shift2Labs/Systom) | Developer-oriented Finder alternative |
| **Systom.Shot** | Screenshot + quick annotation |
| Systom.IO | I/O utilities (suite sibling) |
| Systom.Text | Text utilities (suite sibling) |

## License

See [`LICENSE`](LICENSE) — proprietary and confidential; all rights reserved by Shift 2 Labs.
