import AppKit
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settings: ShotSettingsStore

    var body: some View {
        Form {
            Section("Save location") {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    TextField("Folder", text: $settings.saveLocationPath)
                        .textFieldStyle(.roundedBorder)
                    Button("Choose…") {
                        chooseSaveLocation()
                    }
                }
                Text("Captures are written here using the filename template.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Defaults") {
                Picker("Image format", selection: $settings.defaultFormat) {
                    ForEach(CaptureFormat.allCases) { format in
                        Text(format.displayName).tag(format)
                    }
                }
                .pickerStyle(.segmented)

                Toggle("Copy capture to clipboard", isOn: $settings.copyToClipboard)

                TextField("Filename template", text: $settings.filenameTemplate)
                    .textFieldStyle(.roundedBorder)
                Text("Tokens: {date} {time} {mode} {ext}")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                Button("Reset to defaults") {
                    settings.resetToDefaults()
                }
            }
        }
        .formStyle(.grouped)
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func chooseSaveLocation() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.allowsMultipleSelection = false
        panel.directoryURL = settings.saveLocationURL
        panel.prompt = "Select"
        panel.message = "Choose where Systom.Shot saves new captures."
        if panel.runModal() == .OK, let url = panel.url {
            settings.saveLocationPath = url.path
        }
    }
}
