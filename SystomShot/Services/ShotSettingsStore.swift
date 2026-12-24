import Combine
import Foundation

/// Persisted preferences for capture destination, format, and clipboard behavior.
@MainActor
final class ShotSettingsStore: ObservableObject {
    static let saveLocationKey = "systom.shot.saveLocation"
    static let defaultFormatKey = "systom.shot.defaultFormat"
    static let copyToClipboardKey = "systom.shot.copyToClipboard"
    static let filenameTemplateKey = "systom.shot.filenameTemplate"

    @Published var saveLocationPath: String {
        didSet { defaults.set(saveLocationPath, forKey: Self.saveLocationKey) }
    }

    @Published var defaultFormat: CaptureFormat {
        didSet { defaults.set(defaultFormat.rawValue, forKey: Self.defaultFormatKey) }
    }

    @Published var copyToClipboard: Bool {
        didSet { defaults.set(copyToClipboard, forKey: Self.copyToClipboardKey) }
    }

    @Published var filenameTemplate: String {
        didSet { defaults.set(filenameTemplate, forKey: Self.filenameTemplateKey) }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let stored = defaults.string(forKey: Self.saveLocationKey), !stored.isEmpty {
            saveLocationPath = stored
        } else {
            saveLocationPath = Self.defaultSaveLocationPath()
        }

        if let raw = defaults.string(forKey: Self.defaultFormatKey),
           let format = CaptureFormat(rawValue: raw) {
            defaultFormat = format
        } else {
            defaultFormat = .png
        }

        if defaults.object(forKey: Self.copyToClipboardKey) != nil {
            copyToClipboard = defaults.bool(forKey: Self.copyToClipboardKey)
        } else {
            copyToClipboard = true
        }

        if let template = defaults.string(forKey: Self.filenameTemplateKey), !template.isEmpty {
            filenameTemplate = template
        } else {
            filenameTemplate = CaptureFilename.defaultTemplate
        }
    }

    var saveLocationURL: URL {
        URL(fileURLWithPath: saveLocationPath, isDirectory: true)
    }

    func makeFileName(mode: CaptureMode, date: Date = Date()) -> String {
        CaptureFilename.make(
            template: filenameTemplate,
            mode: mode,
            format: defaultFormat,
            date: date
        )
    }

    func makeDestinationURL(mode: CaptureMode, date: Date = Date()) -> URL {
        saveLocationURL.appendingPathComponent(makeFileName(mode: mode, date: date))
    }

    func resetToDefaults() {
        saveLocationPath = Self.defaultSaveLocationPath()
        defaultFormat = .png
        copyToClipboard = true
        filenameTemplate = CaptureFilename.defaultTemplate
    }

    static func defaultSaveLocationPath() -> String {
        let pictures = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first
        let base = pictures ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("Systom.Shot", isDirectory: true).path
    }
}
