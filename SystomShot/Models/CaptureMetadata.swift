import Foundation

/// Lightweight record describing a finished (or staged) capture.
struct CaptureMetadata: Identifiable, Equatable, Codable, Sendable {
    var id: UUID
    var fileName: String
    var fileURL: URL?
    var mode: CaptureMode
    var format: CaptureFormat
    var pixelWidth: Int
    var pixelHeight: Int
    var createdAt: Date
    var copiedToClipboard: Bool

    init(
        id: UUID = UUID(),
        fileName: String,
        fileURL: URL? = nil,
        mode: CaptureMode,
        format: CaptureFormat,
        pixelWidth: Int,
        pixelHeight: Int,
        createdAt: Date = Date(),
        copiedToClipboard: Bool = false
    ) {
        self.id = id
        self.fileName = fileName
        self.fileURL = fileURL
        self.mode = mode
        self.format = format
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.createdAt = createdAt
        self.copiedToClipboard = copiedToClipboard
    }

    var pixelSizeLabel: String {
        "\(pixelWidth)×\(pixelHeight)"
    }

    var byteSizeEstimate: Int {
        // Rough uncompressed RGBA estimate; useful for gallery placeholders until real captures land.
        max(pixelWidth, 0) * max(pixelHeight, 0) * 4
    }
}
