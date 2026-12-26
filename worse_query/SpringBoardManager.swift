//
//  SpringBoardManager.swift
//  worse_query / Gester
//
//  Drives runtime SpringBoard tweaks through the bundled Terminus engine
//  (KRW + RemoteCall). Terminus requires an exact machine/build profile.
//

import Foundation
import SwiftUI

struct SpringBoardTweak: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let isRisky: Bool
    let notes: String?
    var isEnabled: Bool = false
}

@MainActor
final class SpringBoardManager: ObservableObject {
    static let shared = SpringBoardManager()

    @Published var tweaks: [SpringBoardTweak] = [
        SpringBoardTweak(
            id: "revealer-overlay",
            title: "Revealer Overlay",
            subtitle: "Install an animated SpringBoard overlay that stays active after Gester closes.",
            symbol: "sparkles",
            isRisky: false,
            notes: "Uses Terminus RemoteCall to build a UIWindow inside SpringBoard. The overlay persists until SpringBoard restarts."
        )
    ]

    @Published private(set) var phase: SpringBoardPhase = .idle
    @Published private(set) var isRunning = false
    @Published private(set) var statusMessage = "Terminus engine idle"
    @Published private(set) var logs: String = ""

    private let defaults = UserDefaults.standard
    private var logLineCount = 0
    private var demoLogTimer: Timer?
    private var demoLogOffset: UInt64 = 0

    private var demoLogPath: String {
        (NSHomeDirectory() as NSString).appendingPathComponent("Documents/Demo.log")
    }

    var targetDescription: String {
        SpringBoardTargetDescription()
    }

    var isTargetSupported: Bool {
        SpringBoardTargetSupported()
    }

    private init() {
        for index in tweaks.indices {
            let id = tweaks[index].id
            tweaks[index].isEnabled = defaults.bool(forKey: "sb.tweak.enabled.\(id)")
        }

        let args = ProcessInfo.processInfo.arguments
        if args.contains("-sbSelfTest") {
            DispatchQueue.main.async { self.runSelfTest() }
        } else if args.contains("-sbOverlay") {
            if let index = tweaks.firstIndex(where: { $0.id == "revealer-overlay" }) {
                tweaks[index].isEnabled = true
            }
            DispatchQueue.main.async { self.applyEnabledTweaks() }
        } else if args.contains("-sbDemo") {
            DispatchQueue.main.async { self.runDemo() }
        }
    }

    func saveTweakState(_ tweak: SpringBoardTweak) {
        guard let index = tweaks.firstIndex(where: { $0.id == tweak.id }) else { return }
        tweaks[index] = tweak
        defaults.set(tweak.isEnabled, forKey: "sb.tweak.enabled.\(tweak.id)")
    }

    private func appendLog(_ line: String) {
        guard !line.isEmpty else { return }
        logLineCount += 1
        if logLineCount > 600 {
            logs = ""
            logLineCount = 1
        }
        logs.append(line)
        logs.append("\n")
    }

    private func resetLog() {
        logs = ""
        logLineCount = 0
    }

    private func phaseTitle(_ phase: SpringBoardPhase) -> String {
        switch phase {
        case .idle: return "Idle"
        case .kaslr: return "Defeating KASLR..."
        case .exploit: return "Running exploit..."
        case .find: return "Finding SpringBoard..."
        case .remoteCall: return "RemoteCalling... (1/3)"
        case .remoteCall2: return "RemoteCalling... (2/3)"
        case .remoteCall3: return "RemoteCalling... (3/3)"
        case .done: return "Done"
        case .failed: return "Failed"
        @unknown default: return "Working..."
        }
    }

    private func run(_ work: @escaping (@escaping (SpringBoardPhase) -> Void, @escaping (String) -> Void) -> Int32, label: String) {
        guard !isRunning else { return }
        guard isTargetSupported else {
            statusMessage = "Terminus has no profile for \(targetDescription)."
            return
        }
        isRunning = true
        phase = .kaslr
        statusMessage = label
        resetLog()

        let phaseBlock: (SpringBoardPhase) -> Void = { newPhase in
            DispatchQueue.main.async {
                self.phase = newPhase
                self.statusMessage = self.phaseTitle(newPhase)
                if newPhase == .failed || newPhase == .done {
                    UIApplication.shared.isIdleTimerDisabled = false
                }
            }
        }
        let logBlock: (String) -> Void = { line in
            DispatchQueue.main.async {
                self.appendLog(line)
            }
        }

        UIApplication.shared.isIdleTimerDisabled = true
        DispatchQueue.global(qos: .userInitiated).async {
            let status = work(phaseBlock, logBlock)
            DispatchQueue.main.async {
                self.isRunning = false
                if status == 0 {
                    self.statusMessage = "SpringBoard tweak applied."
                } else if self.phase != .failed {
                    self.phase = .failed
                    self.statusMessage = "SpringBoard tweak failed."
                }
            }
        }
    }

    func applyEnabledTweaks() {
        let enabled = tweaks.filter(\.isEnabled)
        guard !enabled.isEmpty else {
            statusMessage = "No SpringBoard tweaks are enabled."
            return
        }
        let overlayEnabled = enabled.contains(where: { $0.id == "revealer-overlay" })
        if overlayEnabled {
            run({
                SpringBoardRunOverlay($0, $1)
            }, label: "Applying SpringBoard tweaks...")
        }
    }

    func runSelfTest() {
        run({
            SpringBoardRunSelfTest($0, $1)
        }, label: "Testing RemoteCall...")
    }

    func runDemo() {
        guard !isRunning else { return }
        guard isTargetSupported else {
            statusMessage = "Terminus has no profile for \(targetDescription)."
            return
        }
        isRunning = true
        phase = .kaslr
        statusMessage = "Running Terminus demo..."
        resetLog()
        appendLog("Starting Terminus demo (demo/app)...")

        demoLogOffset = 0
        pollDemoLog()
        demoLogTimer?.invalidate()
        demoLogTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.pollDemoLog() }
        }

        UIApplication.shared.isIdleTimerDisabled = true
        RemoteCallRun { [weak self] demoPhase in
            DispatchQueue.main.async {
                guard let self else { return }
                let mapped = SpringBoardPhase(rawValue: demoPhase.rawValue) ?? .idle
                self.phase = mapped
                self.statusMessage = self.phaseTitle(mapped)
                if demoPhase == .done || demoPhase == .failed {
                    self.finishDemo(success: demoPhase == .done)
                }
            }
        }
    }

    private func finishDemo(success: Bool) {
        demoLogTimer?.invalidate()
        demoLogTimer = nil
        pollDemoLog()
        isRunning = false
        if !success && phase != .failed {
            phase = .failed
        }
        statusMessage = success ? "Terminus demo finished." : "Terminus demo failed."
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func pollDemoLog() {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: demoLogPath)) else { return }
        if data.count < Int(demoLogOffset) {
            demoLogOffset = 0
        }
        guard data.count > Int(demoLogOffset) else { return }
        let newData = data.subdata(in: Int(demoLogOffset)..<data.count)
        demoLogOffset = UInt64(data.count)
        if let text = String(data: newData, encoding: .utf8) {
            for line in text.split(separator: "\n", omittingEmptySubsequences: true) {
                appendLog(String(line))
            }
        }
    }

    func clearLogs() {
        resetLog()
    }
}
