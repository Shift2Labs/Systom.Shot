import AppKit
import Foundation

/// Lightweight assertion runner (no XCTest dependency) for CI/`scripts/test.sh`.
@main
enum ShotLogicTests {
    static var failures = 0

    static func main() {
        testCaptureFilenameTokens()
        testCaptureFilenameSanitization()
        testCaptureMetadataBasics()
        testShotSettingsStoreDefaultsAndPersistence()
        testShotSettingsStoreDestinationURL()

        if failures == 0 {
            print("All tests passed.")
        } else {
            fputs("\(failures) test(s) failed.\n", stderr)
            exit(1)
        }
    }

    static func expect(_ condition: @autoclosure () -> Bool, _ message: String) {
        if !condition() {
            failures += 1
            fputs("FAIL: \(message)\n", stderr)
        }
    }

    static func onMainActor(_ work: @escaping @MainActor () -> Void) {
        let done = DispatchSemaphore(value: 0)
        Task { @MainActor in
            work()
            done.signal()
        }
        let deadline = Date().addingTimeInterval(10)
        while done.wait(timeout: .now() + 0.05) == .timedOut {
            RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.05))
            if Date() > deadline {
                failures += 1
                fputs("FAIL: timed out waiting for MainActor work\n", stderr)
                return
            }
        }
    }

    // MARK: - CaptureFilename

    static func testCaptureFilenameTokens() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        let components = DateComponents(
            calendar: calendar,
            timeZone: calendar.timeZone,
            year: 2026,
            month: 3,
            day: 24,
            hour: 15,
            minute: 4,
            second: 9
        )
        let date = calendar.date(from: components)!

        let name = CaptureFilename.make(
            template: "Shot-{date}-{time}-{mode}.{ext}",
            mode: .region,
            format: .png,
            date: date,
            calendar: calendar,
            timeZone: calendar.timeZone
        )
        expect(name == "Shot-2026-03-24-150409-region.png", "filename tokens assembled: \(name)")

        let jpeg = CaptureFilename.make(
            template: "{mode}.{ext}",
            mode: .fullScreen,
            format: .jpeg,
            date: date,
            calendar: calendar,
            timeZone: calendar.timeZone
        )
        expect(jpeg == "fullScreen.jpg", "jpeg extension: \(jpeg)")
    }

    static func testCaptureFilenameSanitization() {
        let dirty = CaptureFilename.sanitizeFileName("bad/name:with*chars.png")
        expect(dirty == "bad_name_with_chars.png", "sanitize illegal chars: \(dirty)")

        let empty = CaptureFilename.sanitizeFileName("   ")
        expect(empty == "capture.png", "empty falls back: \(empty)")
    }

    // MARK: - CaptureMetadata

    static func testCaptureMetadataBasics() {
        let meta = CaptureMetadata(
            fileName: "demo.png",
            mode: .window,
            format: .png,
            pixelWidth: 1280,
            pixelHeight: 720,
            copiedToClipboard: true
        )
        expect(meta.pixelSizeLabel == "1280×720", "pixel label: \(meta.pixelSizeLabel)")
        expect(meta.byteSizeEstimate == 1280 * 720 * 4, "byte estimate")
        expect(meta.mode == .window, "mode preserved")
        expect(meta.copiedToClipboard, "clipboard flag")
    }

    // MARK: - ShotSettingsStore

    static func testShotSettingsStoreDefaultsAndPersistence() {
        onMainActor {
            let suiteName = "com.shift2labs.systom.shot.tests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: suiteName) else {
                expect(false, "could not create test UserDefaults suite")
                return
            }
            defaults.removePersistentDomain(forName: suiteName)

            let store = ShotSettingsStore(defaults: defaults)
            expect(store.defaultFormat == .png, "default format is PNG")
            expect(store.copyToClipboard, "copy-to-clipboard defaults on")
            expect(
                store.filenameTemplate == CaptureFilename.defaultTemplate,
                "default filename template"
            )
            expect(
                store.saveLocationPath.contains("Systom.Shot"),
                "default save path mentions Systom.Shot: \(store.saveLocationPath)"
            )

            store.defaultFormat = .jpeg
            store.copyToClipboard = false
            store.filenameTemplate = "cap-{mode}.{ext}"
            store.saveLocationPath = "/tmp/SystomShotTest"

            let reloaded = ShotSettingsStore(defaults: defaults)
            expect(reloaded.defaultFormat == .jpeg, "format persists")
            expect(!reloaded.copyToClipboard, "clipboard toggle persists")
            expect(reloaded.filenameTemplate == "cap-{mode}.{ext}", "template persists")
            expect(reloaded.saveLocationPath == "/tmp/SystomShotTest", "save path persists")

            reloaded.resetToDefaults()
            expect(reloaded.defaultFormat == .png, "reset format")
            expect(reloaded.copyToClipboard, "reset clipboard")
            expect(
                reloaded.filenameTemplate == CaptureFilename.defaultTemplate,
                "reset template"
            )

            defaults.removePersistentDomain(forName: suiteName)
        }
    }

    static func testShotSettingsStoreDestinationURL() {
        onMainActor {
            let suiteName = "com.shift2labs.systom.shot.tests.\(UUID().uuidString)"
            guard let defaults = UserDefaults(suiteName: suiteName) else {
                expect(false, "could not create test UserDefaults suite")
                return
            }
            defaults.removePersistentDomain(forName: suiteName)

            let store = ShotSettingsStore(defaults: defaults)
            store.saveLocationPath = "/tmp/SystomShotDest"
            store.defaultFormat = .png
            store.filenameTemplate = "fixed-{mode}.{ext}"

            let url = store.makeDestinationURL(mode: .window)
            expect(url.path == "/tmp/SystomShotDest/fixed-window.png", "destination URL: \(url.path)")

            defaults.removePersistentDomain(forName: suiteName)
        }
    }
}
