//
//  ContentView.swift
//  worse_query / Gester
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "gauge.with.needle.fill")
                }
                .tag(0)

            TweaksListView()
                .tabItem {
                    Label("Tweaks", systemImage: "slider.horizontal.3")
                }
                .tag(1)

            SpringBoardTweaksView()
                .tabItem {
                    Label("SpringBoard", systemImage: "wand.and.stars")
                }
                .tag(5)

            IntelligenceView()
                .tabItem {
                    Label("AI & Siri", systemImage: "sparkles")
                }
                .tag(2)

            CustomEditorView()
                .tabItem {
                    Label("Custom", systemImage: "terminal.fill")
                }
                .tag(3)

            SettingsConsoleView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
    }
}
