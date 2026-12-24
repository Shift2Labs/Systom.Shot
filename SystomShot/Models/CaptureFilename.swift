import Foundation

/// Builds capture filenames from a small template language.
///
/// Supported tokens:
/// - `{date}` — `yyyy-MM-dd`
/// - `{time}` — `HHmmss`
/// - `{mode}` — capture mode raw value (`region`, `window`, `fullScreen`)
/// - `{ext}` — format path extension (`png`, `jpg`)
enum CaptureFilename {
    static let defaultTemplate = "SystomShot-{date}-{time}-{mode}.{ext}"

    static func make(
        template: String = defaultTemplate,
        mode: CaptureMode,
        format: CaptureFormat,
        date: Date = Date(),
        calendar: Calendar = .current,
        timeZone: TimeZone = .current
    ) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = calendar
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = timeZone
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let dateToken = dateFormatter.string(from: date)

        dateFormatter.dateFormat = "HHmmss"
        let timeToken = dateFormatter.string(from: date)

        var result = template
        result = result.replacingOccurrences(of: "{date}", with: dateToken)
        result = result.replacingOccurrences(of: "{time}", with: timeToken)
        result = result.replacingOccurrences(of: "{mode}", with: mode.rawValue)
        result = result.replacingOccurrences(of: "{ext}", with: format.pathExtension)

        return sanitizeFileName(result)
    }

    /// Strip path separators and control characters so the name is safe to join onto a directory.
    static func sanitizeFileName(_ name: String) -> String {
        let illegal = CharacterSet(charactersIn: "/:\\?%*|\"<>\0")
            .union(.newlines)
            .union(.controlCharacters)
        let cleaned = name.unicodeScalars.map { illegal.contains($0) ? "_" : Character($0) }
        let joined = String(cleaned).trimmingCharacters(in: .whitespacesAndNewlines)
        return joined.isEmpty ? "capture.png" : joined
    }
}
