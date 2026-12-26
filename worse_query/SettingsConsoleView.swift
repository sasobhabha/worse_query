//
//  SettingsConsoleView.swift
//  worse_query / Gester
//

import SwiftUI
import UniformTypeIdentifiers

struct SettingsConsoleView: View {
    @ObservedObject var manager = GestaltManager.shared
    @StateObject private var console = Console()

    @State private var appGroupInput: String = ""
    @State private var customPathInput: String = ""
    @State private var showImportPicker = false
    @State private var importStatus: String?

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Sandbox Escape Configuration
                Section("worse_query Configuration") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("App Group Identifier:")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        HStack {
                            TextField("group.cc.forcequit.worse-query", text: $appGroupInput)
                                .font(.system(.body, design: .monospaced))
                                .textInputAutocapitalization(.never)
                                .disableAutocorrection(true)
                            Button("Save") {
                                manager.setAppGroup(appGroupInput)
                            }
                            .buttonStyle(.borderedProminent)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("MobileGestalt Path Override (Optional):")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                        HStack {
                            TextField("Leave blank for auto-discovery", text: $customPathInput)
                                .font(.system(.caption, design: .monospaced))
                                .textInputAutocapitalization(.never)
                                .disableAutocorrection(true)
                            Button("Set") {
                                manager.setCustomPath(customPathInput)
                            }
                            .buttonStyle(.bordered)
                        }
                    }

                    if let path = manager.resolvedPath {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Target Plist:")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                            Text(path)
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(.primary)
                        }
                    }
                }

                // MARK: Backup & Recovery
                Section("Pristine Backup Manager") {
                    LabeledContent("Status", value: manager.backupInfo)

                    if manager.isBackedUp {
                        ShareLink(item: manager.backupFileURL) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Export Backup Plist")
                            }
                        }
                    }

                    Button {
                        showImportPicker = true
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("Import External Backup (.plist)")
                        }
                    }

                    if let importStatus = importStatus {
                        Text(importStatus)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }

                // MARK: Live Console Output
                Section("System Console Logs") {
                    ScrollViewReader { proxy in
                        ScrollView {
                            Text(console.output.isEmpty ? "Ready. Operations will log here." : console.output)
                                .font(.system(.caption2, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id("bottom")
                        }
                        .frame(height: 180)
                        .onChange(of: console.output) { _ in
                            withAnimation {
                                proxy.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }

                    Button("Clear Console") {
                        console.output = ""
                    }
                }
            }
            .navigationTitle("Settings & Logs")
            .onAppear {
                appGroupInput = manager.appGroupIdentifier
                customPathInput = manager.customPlistPath
                console.start()
            }
            .fileImporter(isPresented: $showImportPicker, allowedContentTypes: [.propertyList, .data]) { result in
                switch result {
                case .success(let url):
                    if url.startAccessingSecurityScopedResource() {
                        defer { url.stopAccessingSecurityScopedResource() }
                        if let data = try? Data(contentsOf: url) {
                            do {
                                try manager.importBackup(from: data)
                                importStatus = "Imported successfully!"
                            } catch {
                                importStatus = "Import error: \(error.localizedDescription)"
                            }
                        }
                    }
                case .failure(let err):
                    importStatus = "Picker error: \(err.localizedDescription)"
                }
            }
        }
    }
}
