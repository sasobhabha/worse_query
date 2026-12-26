//
//  SpringBoardTweaksView.swift
//  worse_query / Gester
//
//  Runtime SpringBoard tweaks applied through Terminus RemoteCall.
//

import SwiftUI

struct SpringBoardTweaksView: View {
    @ObservedObject var manager = SpringBoardManager.shared

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("Terminus Engine", systemImage: "cpu")
                                .font(.headline)
                            Spacer()
                            Text("KRW + RemoteCall")
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.purple.opacity(0.15))
                                .foregroundColor(.purple)
                                .cornerRadius(8)
                        }

                        HStack {
                            Text("Target")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(manager.targetDescription)
                                .font(.system(.caption2, design: .monospaced))
                        }

                        HStack {
                            Text("Status")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(manager.statusMessage)
                                .font(.caption)
                                .foregroundColor(manager.isTargetSupported ? .primary : .orange)
                        }

                        if !manager.isTargetSupported {
                            Text("Terminus only supports exact machine/build pairs. This device and build is not in the bundled profile table.")
                                .font(.caption2)
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Terminus Demo") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("17pro-Terminus Demo", systemImage: "play.circle")
                                .font(.headline)
                            Spacer()
                            Text("demo/app")
                                .font(.caption2.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.15))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                        Text("Runs the bundled Terminus demo from the demo/app subfolder: KRW init, then the RemoteCall overlay. Progress and Demo.log output appear in Engine Log.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)

                    Button {
                        manager.runDemo()
                    } label: {
                        HStack {
                            if manager.isRunning {
                                ProgressView()
                            } else {
                                Image(systemName: "play.fill")
                            }
                            Text("Run Terminus Demo")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(manager.isRunning || !manager.isTargetSupported)
                }

                Section("SpringBoard Tweaks") {
                    ForEach(manager.tweaks) { tweak in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(alignment: .center, spacing: 12) {
                                Image(systemName: tweak.symbol)
                                    .font(.title3)
                                    .foregroundColor(tweak.isEnabled ? .purple : .secondary)
                                    .frame(width: 32)

                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text(tweak.title)
                                            .font(.body.weight(.medium))
                                        if tweak.isRisky {
                                            Text("RISK")
                                                .font(.system(size: 9, weight: .bold))
                                                .padding(.horizontal, 4)
                                                .padding(.vertical, 1)
                                                .background(Color.orange.opacity(0.2))
                                                .foregroundColor(.orange)
                                                .cornerRadius(4)
                                        }
                                    }
                                    Text(tweak.subtitle)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Toggle("", isOn: Binding(
                                    get: { tweak.isEnabled },
                                    set: { value in
                                        var copy = tweak
                                        copy.isEnabled = value
                                        manager.saveTweakState(copy)
                                    }
                                ))
                                .labelsHidden()
                            }

                            if let notes = tweak.notes {
                                HStack(alignment: .top, spacing: 4) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.caption2)
                                        .foregroundColor(.orange)
                                    Text(notes)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Button {
                        manager.applyEnabledTweaks()
                    } label: {
                        HStack {
                            if manager.isRunning {
                                ProgressView()
                            } else {
                                Image(systemName: "wand.and.stars")
                            }
                            Text("Apply SpringBoard Tweaks")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .disabled(manager.isRunning || !manager.isTargetSupported)

                    Button {
                        manager.runSelfTest()
                    } label: {
                        Label("Run RemoteCall Self-Test", systemImage: "checkmark.shield")
                    }
                    .disabled(manager.isRunning || !manager.isTargetSupported)
                }

                Section("Engine Log") {
                    ScrollView {
                        Text(manager.logs.isEmpty ? "Terminus output will appear here." : manager.logs)
                            .font(.system(.caption2, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(height: 220)

                    Button("Clear Log") {
                        manager.clearLogs()
                    }
                }
            }
            .navigationTitle("SpringBoard")
        }
    }
}
