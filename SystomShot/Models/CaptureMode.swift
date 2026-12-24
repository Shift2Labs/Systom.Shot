import Foundation

/// Quick-capture modes exposed in the main window and status item.
enum CaptureMode: String, CaseIterable, Identifiable, Codable, Sendable {
    case region
    case window
    case fullScreen

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .region: return "Region"
        case .window: return "Window"
        case .fullScreen: return "Full Screen"
        }
    }

    var systemImage: String {
        switch self {
        case .region: return "rectangle.dashed"
        case .window: return "macwindow"
        case .fullScreen: return "rectangle.inset.filled"
        }
    }

    var helpText: String {
        switch self {
        case .region: return "Drag to select an area of the screen."
        case .window: return "Click a window to capture it."
        case .fullScreen: return "Capture every pixel on the active display."
        }
    }
}
