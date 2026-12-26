//
//  TweaksListView.swift
//  worse_query / Gester
//

import SwiftUI

struct TweaksListView: View {
    @ObservedObject var manager = GestaltManager.shared
    @State private var selectedCategory: TweakCategory? = nil
    @State private var searchText: String = ""

    var filteredTweaks: [Tweak] {
        manager.tweaks.filter { tweak in
            let matchesCategory = selectedCategory == nil || tweak.category == selectedCategory
            let matchesSearch = searchText.isEmpty ||
                tweak.title.localizedCaseInsensitiveContains(searchText) ||
                tweak.subtitle.localizedCaseInsensitiveContains(searchText) ||
                tweak.modifications.contains(where: { $0.key.localizedCaseInsensitiveContains(searchText) })
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Filter Pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        CategoryPill(title: "All", isSelected: selectedCategory == nil) {
                            selectedCategory = nil
                        }
                        ForEach(TweakCategory.allCases) { cat in
                            CategoryPill(title: cat.rawValue, icon: cat.icon, isSelected: selectedCategory == cat) {
                                selectedCategory = cat
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(Color(.systemGroupedBackground))

                List {
                    ForEach(filteredTweaks) { tweak in
                        TweakRowView(tweak: tweak) { updated in
                            manager.saveTweakState(updated)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .searchable(text: $searchText, prompt: "Search tweaks or Gestalt keys")
            }
            .navigationTitle("Tweak Catalog")
        }
    }
}

struct CategoryPill: View {
    let title: String
    var icon: String? = nil
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.caption2)
                }
                Text(title)
                    .font(.caption.bold())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.blue : Color(.secondarySystemBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(16)
        }
    }
}

struct TweakRowView: View {
    let tweak: Tweak
    let onUpdate: (Tweak) -> Void

    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: tweak.symbol)
                    .font(.title3)
                    .foregroundColor(tweak.isEnabled ? .blue : .secondary)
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
                    set: { val in
                        var copy = tweak
                        copy.isEnabled = val
                        onUpdate(copy)
                    }
                ))
                .labelsHidden()
            }

            // Inline Detail Controls (Pickers / Text fields)
            if tweak.isEnabled {
                if let detail = tweak.detail {
                    Divider()
                        .padding(.vertical, 2)

                    switch detail {
                    case .picker(let options):
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Option:")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                            Picker("", selection: Binding(
                                get: { tweak.selectedIndex },
                                set: { idx in
                                    var copy = tweak
                                    copy.selectedIndex = idx
                                    onUpdate(copy)
                                }
                            )) {
                                ForEach(options.indices, id: \.self) { idx in
                                    Text(options[idx]).tag(idx)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                    case .textField(let placeholder, let kind):
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Custom Value:")
                                .font(.caption.bold())
                                .foregroundColor(.secondary)
                            TextField(placeholder, text: Binding(
                                get: { tweak.textValue },
                                set: { str in
                                    var copy = tweak
                                    copy.textValue = str
                                    onUpdate(copy)
                                }
                            ))
                            .textFieldStyle(.roundedBorder)
                            .keyboardType(kind == .numeric ? .numberPad : .default)
                        }
                    }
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
                    .padding(.top, 2)
                }

                // Show target key badge
                HStack {
                    ForEach(tweak.modifications.prefix(2), id: \.key) { mod in
                        Text(mod.key)
                            .font(.system(size: 9, design: .monospaced))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.tertiarySystemBackground))
                            .foregroundColor(.secondary)
                            .cornerRadius(4)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}
