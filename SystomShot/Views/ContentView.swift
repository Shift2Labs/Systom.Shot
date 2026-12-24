import AppKit
import SwiftUI


struct ContentView: View {
    @EnvironmentObject private var settings: ShotSettingsStore
    @EnvironmentObject private var captures: CaptureCoordinator

    var body: some View {
        TabView {
            CapturesView()
                .tabItem {
                    Label("Captures", systemImage: "photo.on.rectangle.angled")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .frame(minWidth: 720, minHeight: 480)
    }
}

struct CapturesView: View {
    @EnvironmentObject private var captures: CaptureCoordinator

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header
            captureActions
            recentGallery
            Spacer(minLength: 0)
            statusBar
        }
        .padding(24)
        .background(ShotPalette.windowBackground)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Systom.Shot")
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .foregroundStyle(ShotPalette.ink)
            Text("Fast screenshots and quick annotation for macOS.")
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundStyle(ShotPalette.muted)
        }
    }

    private var captureActions: some View {
        HStack(spacing: 12) {
            ForEach(CaptureMode.allCases) { mode in
                Button {
                    captures.requestCapture(mode)
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: mode.systemImage)
                            .font(.system(size: 22, weight: .semibold))
                        Text(mode.displayName)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(ShotPalette.actionFill)
                    .foregroundStyle(ShotPalette.ink)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(ShotPalette.actionStroke, lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
                .help(mode.helpText)
                .disabled(captures.isCapturing)
            }
        }
    }

    private var recentGallery: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent captures")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                Spacer()
                if !captures.recentCaptures.isEmpty {
                    Button("Clear") {
                        captures.clearRecent()
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(ShotPalette.accent)
                }
            }

            if captures.recentCaptures.isEmpty {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(ShotPalette.galleryEmpty)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [6, 5]))
                                .foregroundStyle(ShotPalette.actionStroke)
                        )
                    VStack(spacing: 8) {
                        Image(systemName: "rectangle.dashed.badge.record")
                            .font(.system(size: 28, weight: .regular))
                            .foregroundStyle(ShotPalette.muted)
                        Text("No captures yet")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundStyle(ShotPalette.ink)
                        Text("Use Region, Window, or Full Screen to stage your first shot.")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(ShotPalette.muted)
                    }
                    .padding()
                }
                .frame(maxWidth: .infinity, minHeight: 180)
            } else {
                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 160), spacing: 12)],
                        spacing: 12
                    ) {
                        ForEach(captures.recentCaptures) { item in
                            CaptureCard(item: item)
                        }
                    }
                }
            }
        }
    }

    private var statusBar: some View {
        Text(captures.lastStatusMessage)
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .foregroundStyle(ShotPalette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CaptureCard: View {
    let item: CaptureMetadata

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(ShotPalette.galleryEmpty)
                Image(systemName: item.mode.systemImage)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(ShotPalette.accent)
            }
            .frame(height: 88)

            Text(item.fileName)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .lineLimit(2)
                .foregroundStyle(ShotPalette.ink)
            Text(item.mode.displayName)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(ShotPalette.muted)
        }
        .padding(10)
        .background(ShotPalette.actionFill)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(ShotPalette.actionStroke, lineWidth: 1)
        )
    }
}

enum ShotPalette {
    static let windowBackground = Color(nsColor: NSColor.windowBackgroundColor)
    static let ink = Color(red: 0.12, green: 0.14, blue: 0.18)
    static let muted = Color(red: 0.42, green: 0.46, blue: 0.52)
    static let accent = Color(red: 1.0, green: 0.42, blue: 0.29)
    static let actionFill = Color(red: 0.96, green: 0.97, blue: 0.98)
    static let actionStroke = Color(red: 0.86, green: 0.88, blue: 0.91)
    static let galleryEmpty = Color(red: 0.94, green: 0.95, blue: 0.97)
}
