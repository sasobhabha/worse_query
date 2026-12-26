//
//  CustomEditorView.swift
//  worse_query / Gester
//

import SwiftUI

struct CustomEditorView: View {
    @ObservedObject var manager = GestaltManager.shared
    @State private var showAddSheet = false

    // State for new key creation
    @State private var newKey = ""
    @State private var newSubkey = ""
    @State private var newType: CustomMGType = .integer
    @State private var newValue = "1"

    // Raw Plist Viewer
    @State private var showRawViewer = false
    @State private var rawPlistSummary: String = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Custom Key Modifications") {
                    if manager.customKeys.isEmpty {
                        Text("No custom keys added. Tap '+' above to add arbitrary MobileGestalt keys.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                    } else {
                        ForEach(manager.customKeys) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(item.key)
                                            .font(.system(.subheadline, design: .monospaced).bold())
                                        Text("(\(item.type))")
                                            .font(.caption2)
                                            .foregroundColor(.blue)
                                    }

                                    if let sub = item.subkey, !sub.isEmpty {
                                        Text("Subkey: \(sub)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }

                                    Text("Value: \(item.rawValue)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Toggle("", isOn: Binding(
                                    get: { item.isEnabled },
                                    set: { val in
                                        if let idx = manager.customKeys.firstIndex(where: { $0.id == item.id }) {
                                            manager.customKeys[idx].isEnabled = val
                                            manager.saveCustomKeys()
                                        }
                                    }
                                ))
                                .labelsHidden()
                            }
                        }
                        .onDelete { offsets in
                            manager.customKeys.remove(atOffsets: offsets)
                            manager.saveCustomKeys()
                        }
                    }
                }

                Section("Raw Plist Inspection") {
                    Button {
                        inspectLivePlist()
                    } label: {
                        HStack {
                            Image(systemName: "doc.text.magnifyingglass")
                            Text("Inspect Live Plist CacheExtra")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Custom Key Editor")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                NavigationStack {
                    Form {
                        Section("Gestalt Key Details") {
                            TextField("Key (e.g. oPeik/9e8lQWMszEjbPzng)", text: $newKey)
                                .textInputAutocapitalization(.never)
                                .disableAutocorrection(true)
                                .font(.system(.body, design: .monospaced))

                            TextField("Subkey (Optional, e.g. ArtworkDeviceSubType)", text: $newSubkey)
                                .textInputAutocapitalization(.never)
                                .disableAutocorrection(true)
                                .font(.system(.body, design: .monospaced))

                            Picker("Type", selection: $newType) {
                                ForEach(CustomMGType.allCases) { t in
                                    Text(t.rawValue).tag(t)
                                }
                            }

                            if newType != .remove {
                                TextField("Value", text: $newValue)
                                    .keyboardType(newType == .integer ? .numberPad : .default)
                                    .font(.system(.body, design: .monospaced))
                            }
                        }
                    }
                    .navigationTitle("Add Custom Key")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancel") { showAddSheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Save") {
                                let key = CustomMGKey(
                                    key: newKey.trimmingCharacters(in: .whitespacesAndNewlines),
                                    subkey: newSubkey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : newSubkey.trimmingCharacters(in: .whitespacesAndNewlines),
                                    type: newType.rawValue,
                                    rawValue: newType == .remove ? "" : newValue,
                                    isEnabled: true
                                )
                                manager.customKeys.append(key)
                                manager.saveCustomKeys()
                                newKey = ""
                                newSubkey = ""
                                newValue = "1"
                                showAddSheet = false
                            }
                            .disabled(newKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }
            }
            .sheet(isPresented: $showRawViewer) {
                NavigationStack {
                    ScrollView {
                        Text(rawPlistSummary)
                            .font(.system(.caption, design: .monospaced))
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .navigationTitle("Live CacheExtra")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showRawViewer = false }
                        }
                    }
                }
            }
        }
    }

    private func inspectLivePlist() {
        guard let token = manager.acquireSandboxAccess() else {
            rawPlistSummary = "Could not obtain sandbox token. Error: \(manager.statusMessage)"
            showRawViewer = true
            return
        }
        defer { manager.releaseSandboxAccess(access: token.access) }

        let url = URL(fileURLWithPath: token.targetPath)
        guard let data = try? Data(contentsOf: url),
              let dict = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any] else {
            rawPlistSummary = "Failed to parse plist at \(token.targetPath)"
            showRawViewer = true
            return
        }

        if let extra = dict["CacheExtra"] as? [String: Any] {
            if let pretty = try? PropertyListSerialization.data(fromPropertyList: extra, format: .xml, options: 0),
               let str = String(data: pretty, encoding: .utf8) {
                rawPlistSummary = str
            } else {
                rawPlistSummary = "\(extra)"
            }
        } else {
            rawPlistSummary = "CacheExtra is currently empty or not present in plist."
        }
        showRawViewer = true
    }
}
