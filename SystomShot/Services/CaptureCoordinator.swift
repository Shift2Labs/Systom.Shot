import Combine
import Foundation

/// Placeholder coordinator for future ScreenCaptureKit workflows.
///
/// v0.1.0 wires UI actions through this type so capture entry points are ready
/// without implementing the full capture pipeline yet.
@MainActor
final class CaptureCoordinator: ObservableObject {
    @Published private(set) var recentCaptures: [CaptureMetadata] = []
    @Published private(set) var lastStatusMessage: String = "Ready to capture."
    @Published private(set) var isCapturing = false

    private let settings: ShotSettingsStore

    init(settings: ShotSettingsStore) {
        self.settings = settings
    }

    func requestCapture(_ mode: CaptureMode) {
        guard !isCapturing else { return }
        isCapturing = true
        defer { isCapturing = false }

        let fileName = settings.makeFileName(mode: mode)
        let destination = settings.makeDestinationURL(mode: mode)
        let placeholder = CaptureMetadata(
            fileName: fileName,
            fileURL: destination,
            mode: mode,
            format: settings.defaultFormat,
            pixelWidth: 0,
            pixelHeight: 0,
            copiedToClipboard: settings.copyToClipboard
        )

        // Scaffold: record intent only. Real ScreenCaptureKit capture lands in a later release.
        recentCaptures.insert(placeholder, at: 0)
        if recentCaptures.count > 24 {
            recentCaptures = Array(recentCaptures.prefix(24))
        }
        lastStatusMessage = "\(mode.displayName) capture staged → \(fileName)"
    }

    func clearRecent() {
        recentCaptures.removeAll()
        lastStatusMessage = "Cleared recent captures."
    }
}
