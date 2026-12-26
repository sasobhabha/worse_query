//
//  IntelligenceView.swift
//  worse_query / Gester
//

import SwiftUI

struct IntelligenceView: View {
    @ObservedObject var manager = GestaltManager.shared
    @State private var selectedSpoofModelIndex: Int = 0
    @State private var customSpoofModel: String = ""
    @State private var showSuccessAlert = false

    let spoofProfiles = [
        ("None (Keep Native Hardware)", ""),
        ("iPhone 15 Pro", "iPhone16,1"),
        ("iPhone 15 Pro Max", "iPhone16,2"),
        ("iPhone 16 Pro", "iPhone17,1"),
        ("iPhone 16 Pro Max", "iPhone17,2"),
        ("iPhone 17 Pro", "iPhone18,1")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "sparkles")
                                .font(.title)
                                .foregroundColor(.purple)
                            Text("Apple Intelligence Enabler")
                                .font(.headline)
                        }

                        Text("Unlocks Apple Intelligence and new Siri UI on iOS by setting US regulatory eligibility flags and optionally spoofing an A17 Pro / A18 hardware model in MobileGestalt CacheExtra.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Regulatory Region & Feature Keys") {
                    LabeledContent("Apple Intelligence Bit", value: "A62OafQ85EJAiiqKn4agtg = 1")
                    LabeledContent("Regulatory Region", value: "h63QSdBCiT/z0WU6rdQv6Q = LL")
                    LabeledContent("Region Code", value: "yK+xavymRGZ3xWc1tb8XDg = LL/A")
                    LabeledContent("US Model Code", value: "97JDvERpVwO+GHtthIh7hA = N104AP")
                }
                .font(.footnote)

                Section("Hardware Model Spoofing") {
                    Picker("Target Hardware", selection: $selectedSpoofModelIndex) {
                        ForEach(spoofProfiles.indices, id: \.self) { idx in
                            Text(spoofProfiles[idx].0).tag(idx)
                        }
                    }

                    if selectedSpoofModelIndex != 0 {
                        let code = spoofProfiles[selectedSpoofModelIndex].1
                        LabeledContent("ProductType", value: code)
                            .font(.footnote)
                    }

                    Text("If your device does not natively support Apple Intelligence (e.g. iPhone 14 or older), select iPhone 15 Pro or iPhone 16 Pro. Note: Extended model spoofing may affect Face ID or camera profiles on some firmware.")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Section {
                    Button {
                        Task {
                            let chosen = spoofProfiles[selectedSpoofModelIndex].1
                            await manager.applyAppleIntelligence(spoofModel: chosen.isEmpty ? nil : chosen)
                            showSuccessAlert = true
                        }
                    } label: {
                        HStack {
                            if manager.isBusy {
                                ProgressView()
                                    .padding(.trailing, 4)
                            }
                            Spacer()
                            Text("Activate Apple Intelligence")
                                .bold()
                            Spacer()
                        }
                    }
                    .disabled(manager.isBusy)
                }
            }
            .navigationTitle("Intelligence & Siri")
            .alert("Status", isPresented: $showSuccessAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(manager.statusMessage)
            }
        }
    }
}
