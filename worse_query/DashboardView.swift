//
//  DashboardView.swift
//  worse_query / Gester
//

import SwiftUI
import UIKit

struct DashboardView: View {
    @ObservedObject var manager = GestaltManager.shared
    @ObservedObject var respring = RespringManager.shared
    @State private var showRestoreConfirm = false
    @State private var showRespringConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // MARK: Gester Logo Header
                    VStack(spacing: 6) {
                        if let logo = UIImage(named: "GesterLogo") {
                            Image(uiImage: logo)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 88, height: 88)
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                        }
                        Text("Gester")
                            .font(.largeTitle.bold())
                        Text("MobileGestalt Tweaker")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 4)

                    // MARK: Status Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("Gester Engine", systemImage: "cpu.fill")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Spacer()
                            Text("worse_query")
                                .font(.caption.bold())
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.blue.opacity(0.15))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("App Group:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(manager.appGroupIdentifier)
                                    .font(.system(.caption, design: .monospaced))
                                    .foregroundColor(.primary)
                            }

                            HStack {
                                Text("Active Tweaks:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                let count = manager.tweaks.filter(\.isEnabled).count + manager.customKeys.filter(\.isEnabled).count
                                Text("\(count) enabled")
                                    .font(.subheadline.bold())
                                    .foregroundColor(count > 0 ? .green : .secondary)
                            }

                            HStack {
                                Text("Factory Backup:")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(manager.backupInfo)
                                    .font(.caption)
                                    .foregroundColor(manager.isBackedUp ? .green : .orange)
                            }
                        }

                        if !manager.statusMessage.isEmpty {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "info.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.caption)
                                Text(manager.statusMessage)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.top, 4)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)

                    // MARK: Primary Actions
                    VStack(spacing: 12) {
                        Button {
                            Task {
                                await manager.applyAllTweaks()
                            }
                        } label: {
                            HStack {
                                if manager.isBusy {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Image(systemName: "bolt.fill")
                                }
                                Text("Apply Enabled Tweaks")
                                    .bold()
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(manager.isBusy)

                        HStack(spacing: 12) {
                            Button {
                                showRespringConfirm = true
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.clockwise.circle.fill")
                                    Text("Respring")
                                        .bold()
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple.opacity(0.15))
                                .foregroundColor(.purple)
                                .cornerRadius(12)
                            }

                            Button {
                                showRestoreConfirm = true
                            } label: {
                                HStack {
                                    Image(systemName: "arrow.counterclockwise.circle.fill")
                                    Text("Restore Pristine")
                                        .bold()
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.15))
                                .foregroundColor(.red)
                                .cornerRadius(12)
                            }
                            .disabled(!manager.isBackedUp || manager.isBusy)
                        }
                    }

                    // MARK: Quick Feature Toggles
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Quick Toggles")
                            .font(.headline)
                            .padding(.horizontal, 4)

                        let quickIds = ["dynamic-island", "aod", "boot-chime", "charge-limit", "shutter-sound"]
                        ForEach(manager.tweaks.filter { quickIds.contains($0.id) }) { tweak in
                            HStack {
                                Image(systemName: tweak.symbol)
                                    .frame(width: 28)
                                    .foregroundColor(.blue)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(tweak.title)
                                        .font(.subheadline.bold())
                                    Text(tweak.subtitle)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                Toggle("", isOn: Binding(
                                    get: { tweak.isEnabled },
                                    set: { val in
                                        var updated = tweak
                                        updated.isEnabled = val
                                        manager.saveTweakState(updated)
                                    }
                                ))
                                .labelsHidden()
                            }
                            .padding(.vertical, 4)
                            Divider()
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)
                }
                .padding()
            }
            .navigationTitle("Gester")
            .confirmationDialog("Respring Device?", isPresented: $showRespringConfirm, titleVisibility: .visible) {
                Button("Respring Now", role: .destructive) {
                    respring.respring()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This triggers a fast SpringBoard reload via WebKit to apply Gestalt tweaks immediately without a full reboot.")
            }
            .confirmationDialog("Restore Factory MobileGestalt Plist?", isPresented: $showRestoreConfirm, titleVisibility: .visible) {
                Button("Restore Pristine Backup", role: .destructive) {
                    Task {
                        await manager.restorePristineBackup()
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("All CacheExtra additions and CacheData patches will be safely removed, reverting MobileGestalt to your pristine factory backup.")
            }
        }
    }
}
