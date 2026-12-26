//
//  GestaltManager.swift
//  worse_query / Gester
//

import Foundation
import SwiftUI
import CryptoKit

@MainActor
final class GestaltManager: ObservableObject {

    static let shared = GestaltManager()

    // MARK: - State Properties
    @Published var tweaks: [Tweak] = []
    @Published var customKeys: [CustomMGKey] = []
    @Published var appGroupIdentifier: String = "group.cc.forcequit.worse-query"
    @Published var customPlistPath: String = ""

    @Published private(set) var isBusy: Bool = false
    @Published private(set) var statusMessage: String = "Ready"
    @Published private(set) var resolvedPath: String?
    @Published private(set) var hasSandboxAccess: Bool = false
    @Published private(set) var isBackedUp: Bool = false
    @Published private(set) var backupInfo: String = "No backup yet"
    @Published private(set) var activeHandle: Int64 = -1

    private let defaults = UserDefaults.standard
    private let fileManager = FileManager.default

    // MARK: - Backup File Paths
    private var backupDirectory: URL {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("GestaltBackup", isDirectory: true)
    }

    private var backupPlistURL: URL {
        backupDirectory.appendingPathComponent("com.apple.MobileGestalt.plist")
    }

    private var backupMetaURL: URL {
        backupDirectory.appendingPathComponent("backup_meta.json")
    }

    var backupFileURL: URL { backupPlistURL }

    // MARK: - Init
    private init() {
        if let savedGroup = defaults.string(forKey: "gester.appGroup"), !savedGroup.isEmpty {
            self.appGroupIdentifier = savedGroup
        }
        if let savedPath = defaults.string(forKey: "gester.customPath"), !savedPath.isEmpty {
            self.customPlistPath = savedPath
        }

        // Load catalog tweaks
        var loaded = TweakCatalog.available()
        for i in loaded.indices {
            let id = loaded[i].id
            loaded[i].isEnabled = defaults.bool(forKey: "tweak.enabled.\(id)")
            if let savedIdx = defaults.object(forKey: "tweak.picker.\(id)") as? Int {
                loaded[i].selectedIndex = savedIdx
            }
            if let savedText = defaults.string(forKey: "tweak.text.\(id)") {
                loaded[i].textValue = savedText
            }
        }
        self.tweaks = loaded

        // Load custom keys
        if let data = defaults.data(forKey: "gester.customKeys"),
           let decoded = try? JSONDecoder().decode([CustomMGKey].self, from: data) {
            self.customKeys = decoded
        }

        refreshBackupState()
        resolveInitialPath()
    }

    // MARK: - Persistence
    func saveTweakState(_ tweak: Tweak) {
        if let idx = tweaks.firstIndex(where: { $0.id == tweak.id }) {
            tweaks[idx] = tweak
            defaults.set(tweak.isEnabled, forKey: "tweak.enabled.\(tweak.id)")
            defaults.set(tweak.selectedIndex, forKey: "tweak.picker.\(tweak.id)")
            defaults.set(tweak.textValue, forKey: "tweak.text.\(tweak.id)")
        }
    }

    func saveCustomKeys() {
        if let encoded = try? JSONEncoder().encode(customKeys) {
            defaults.set(encoded, forKey: "gester.customKeys")
        }
    }

    func setAppGroup(_ newGroup: String) {
        appGroupIdentifier = newGroup.trimmingCharacters(in: .whitespacesAndNewlines)
        defaults.set(appGroupIdentifier, forKey: "gester.appGroup")
    }

    func setCustomPath(_ newPath: String) {
        customPlistPath = newPath.trimmingCharacters(in: .whitespacesAndNewlines)
        defaults.set(customPlistPath, forKey: "gester.customPath")
        resolveInitialPath()
    }

    // MARK: - Path Resolution & worse_query Access
    func resolveInitialPath() {
        if !customPlistPath.isEmpty {
            resolvedPath = customPlistPath
            return
        }
        let access = MobileGestaltAccess()
        if (try? access.activate()) != nil {
            resolvedPath = access.mobileGestaltPath
            access.deactivate()
        }
        if resolvedPath == nil {
            resolvedPath = "/private/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestaltcache/Library/Caches/com.apple.MobileGestalt.plist"
        }
    }

    /// Acquires sandbox extension for the MobileGestalt directory using Ketamine's MobileGestaltAccess engine
    func acquireSandboxAccess() -> (access: MobileGestaltAccess, targetPath: String)? {
        let access = MobileGestaltAccess()
        do {
            try access.activate()
        } catch {
            statusMessage = "Access activation failed: \(error.localizedDescription)"
            return nil
        }

        guard let path = access.mobileGestaltPath, !path.isEmpty else {
            access.deactivate()
            statusMessage = "MobileGestalt path unavailable."
            return nil
        }

        self.resolvedPath = path
        self.hasSandboxAccess = true
        return (access, path)
    }

    func releaseSandboxAccess(access: MobileGestaltAccess) {
        access.deactivate()
        self.hasSandboxAccess = false
    }

    // MARK: - Backup Management
    func refreshBackupState() {
        if fileManager.fileExists(atPath: backupPlistURL.path) {
            isBackedUp = true
            if let attrs = try? fileManager.attributesOfItem(atPath: backupPlistURL.path),
               let size = attrs[.size] as? Int,
               let date = attrs[.creationDate] as? Date {
                let formatter = DateFormatter()
                formatter.dateStyle = .short
                formatter.timeStyle = .short
                backupInfo = "\(formatter.string(from: date)) (\(size / 1024) KB)"
            } else {
                backupInfo = "Pristine backup present"
            }
        } else {
            isBackedUp = false
            backupInfo = "No backup yet (created on 1st apply)"
        }
    }

    private func ensureBackup(from currentData: Data) throws {
        if isBackedUp { return }
        try fileManager.createDirectory(at: backupDirectory, withIntermediateDirectories: true)
        try currentData.write(to: backupPlistURL, options: .withoutOverwriting)

        let digest = SHA256.hash(data: currentData).map { String(format: "%02x", $0) }.joined()
        let meta: [String: Any] = [
            "createdAt": ISO8601DateFormatter().string(from: Date()),
            "bytes": currentData.count,
            "sha256": digest
        ]
        if let json = try? JSONSerialization.data(withJSONObject: meta, options: .prettyPrinted) {
            try? json.write(to: backupMetaURL)
        }
        refreshBackupState()
    }

    func importBackup(from data: Data) throws {
        guard (try? PropertyListSerialization.propertyList(from: data, format: nil)) != nil else {
            throw NSError(domain: "Gester", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid MobileGestalt plist file."])
        }
        try fileManager.createDirectory(at: backupDirectory, withIntermediateDirectories: true)
        try data.write(to: backupPlistURL, options: .atomic)
        refreshBackupState()
        statusMessage = "Backup imported successfully."
    }

    private func writeInPlace(data: Data, to path: String) throws {
        let cPath = (path as NSString).fileSystemRepresentation
        let url = URL(fileURLWithPath: path)

        // Method 1: FileHandle in-place truncation and overwrite
        if let handle = try? FileHandle(forWritingTo: url) {
            do {
                try handle.truncate(atOffset: 0)
                try handle.write(contentsOf: data)
                try handle.synchronize()
                try handle.close()
                return
            } catch {
                try? handle.close()
            }
        }

        // Method 2: POSIX open O_WRONLY | O_TRUNC
        var fd = open(cPath, O_WRONLY | O_TRUNC)
        if fd < 0 {
            // Method 3: POSIX open O_RDWR with ftruncate
            fd = open(cPath, O_RDWR)
            if fd >= 0 {
                ftruncate(fd, 0)
                lseek(fd, 0, SEEK_SET)
            }
        }

        if fd >= 0 {
            defer { close(fd) }
            let bytesWritten = data.withUnsafeBytes { raw in
                write(fd, raw.baseAddress, data.count)
            }
            if bytesWritten == data.count {
                fsync(fd)
                return
            }
        }

        // Method 4: Standard write fallback
        try data.write(to: url, options: [])
    }

    // MARK: - Apply Tweaks
    func applyAllTweaks() async {
        guard !isBusy else { return }
        isBusy = true
        statusMessage = "Consuming sandbox extension via worse_query..."

        defer { isBusy = false }

        guard let token = acquireSandboxAccess() else {
            return
        }
        defer { releaseSandboxAccess(access: token.access) }

        let plistURL = URL(fileURLWithPath: token.targetPath)

        guard let currentData = try? Data(contentsOf: plistURL) else {
            statusMessage = "Failed to read live MobileGestalt plist at \(token.targetPath)."
            return
        }

        // 1. Ensure pristine backup
        do {
            try ensureBackup(from: currentData)
        } catch {
            statusMessage = "Backup creation failed: \(error.localizedDescription)"
            return
        }

        // 2. Parse plist
        guard var plist = (try? PropertyListSerialization.propertyList(from: currentData, format: nil)) as? [String: Any] else {
            statusMessage = "Failed to parse MobileGestalt plist."
            return
        }

        var cacheExtra = (plist["CacheExtra"] as? [String: Any]) ?? [:]
        var appliedCount = 0

        // 3. Apply enabled catalog tweaks
        for tweak in tweaks where tweak.isEnabled {
            var mods = tweak.modifications
            if let detail = tweak.detail {
                switch detail {
                case .picker:
                    if tweak.selectedIndex < tweak.pickerValues.count {
                        let val = tweak.pickerValues[tweak.selectedIndex]
                        mods = tweak.modifications.map { m in
                            m.isPicker ? GestaltModification(key: m.key, subkey: m.subkey, value: val) : m
                        }
                    }
                case .textField:
                    if !tweak.textValue.isEmpty {
                        mods = tweak.modifications.map { m in
                            GestaltModification(key: m.key, subkey: m.subkey, value: .string(tweak.textValue))
                        }
                    }
                }
            }

            for mod in mods {
                applyModification(mod, to: &cacheExtra)
            }
            appliedCount += 1
        }

        // 4. Apply custom keys
        for custom in customKeys where custom.isEnabled {
            if let mod = custom.toModification() {
                applyModification(mod, to: &cacheExtra)
                appliedCount += 1
            }
        }

        plist["CacheExtra"] = cacheExtra

        // 5. Binary CacheData patches if needed
        var binaryPatched = false
        if tweaks.contains(where: { $0.isEnabled && $0.requiresCacheDataPatch }) {
            if let cacheData = plist["CacheData"] as? Data {
                if let patched = try? CacheDataPatcher.applyIPadOSPatch(to: cacheData) {
                    plist["CacheData"] = patched
                    binaryPatched = true
                }
            }
        }

        // Dynamic internal features CacheData bit flips
        for tweak in tweaks where tweak.isEnabled {
            for mod in tweak.modifications where mod.cacheDataKey != nil {
                if var cacheData = plist["CacheData"] as? Data, case .int(let v) = mod.value {
                    try? CacheDataPatcher.set(v, forKey: mod.cacheDataKey!, in: &cacheData)
                    plist["CacheData"] = cacheData
                    binaryPatched = true
                }
            }
        }

        // 6. Serialize and write in place
        guard let newData = try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0) else {
            statusMessage = "Plist binary serialization failed."
            return
        }

        do {
            try writeInPlace(data: newData, to: token.targetPath)
        } catch {
            statusMessage = "Write failed: \(error.localizedDescription)"
            return
        }

        // 7. Verify readback
        if let readback = try? Data(contentsOf: plistURL), readback == newData {
            statusMessage = "Success! Applied \(appliedCount) tweak(s)\(binaryPatched ? " + CacheData patch" : ""). Respring to activate."
        } else {
            // Restore from backup on verification failure
            if let original = try? Data(contentsOf: backupPlistURL) {
                try? writeInPlace(data: original, to: token.targetPath)
            }
            statusMessage = "Verification failed. Original plist was restored for safety."
        }
    }

    private func applyModification(_ mod: GestaltModification, to cacheExtra: inout [String: Any]) {
        switch mod.value {
        case .remove:
            if let sub = mod.subkey {
                if var dict = cacheExtra[mod.key] as? [String: Any] {
                    dict.removeValue(forKey: sub)
                    cacheExtra[mod.key] = dict
                }
            } else {
                cacheExtra.removeValue(forKey: mod.key)
            }
        case .keepCurrent:
            break
        default:
            if let sub = mod.subkey {
                var dict = (cacheExtra[mod.key] as? [String: Any]) ?? [:]
                dict[sub] = mod.value.plistObject
                cacheExtra[mod.key] = dict
            } else {
                cacheExtra[mod.key] = mod.value.plistObject
            }
        }
    }

    // MARK: - Apple Intelligence Preset
    func applyAppleIntelligence(spoofModel: String? = nil) async {
        guard !isBusy else { return }
        isBusy = true
        statusMessage = "Applying Apple Intelligence eligibility..."
        defer { isBusy = false }

        guard let token = acquireSandboxAccess() else { return }
        defer { releaseSandboxAccess(access: token.access) }

        let plistURL = URL(fileURLWithPath: token.targetPath)
        guard let currentData = try? Data(contentsOf: plistURL),
              var plist = (try? PropertyListSerialization.propertyList(from: currentData, format: nil)) as? [String: Any] else {
            statusMessage = "Failed to read live MobileGestalt plist."
            return
        }

        try? ensureBackup(from: currentData)
        var cacheExtra = (plist["CacheExtra"] as? [String: Any]) ?? [:]

        // Enabler keys:
        cacheExtra["A62OafQ85EJAiiqKn4agtg"] = 1       // Apple Intelligence Eligibility
        cacheExtra["h63QSdBCiT/z0WU6rdQv6Q"] = "LL"     // Regulatory Region (US)
        cacheExtra["yK+xavymRGZ3xWc1tb8XDg"] = "LL/A"   // Region Code
        cacheExtra["97JDvERpVwO+GHtthIh7hA"] = "N104AP" // US Regulatory Model

        // Optional model spoof for ineligible older hardware
        if let spoof = spoofModel, !spoof.isEmpty {
            cacheExtra["h9jDsbgj7xIVeIQ8S3/X3Q"] = spoof // ProductType (e.g. iPhone16,1)
        }

        plist["CacheExtra"] = cacheExtra

        guard let newData = try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0) else {
            statusMessage = "Serialization failed."
            return
        }

        do {
            try writeInPlace(data: newData, to: token.targetPath)
            if let readback = try? Data(contentsOf: plistURL), readback == newData {
                statusMessage = "Apple Intelligence enabled! Respring and check Settings."
            } else {
                statusMessage = "Verification mismatch."
            }
        } catch {
            statusMessage = "Write failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Restore Pristine Plist
    func restorePristineBackup() async {
        guard !isBusy else { return }
        guard isBackedUp, let backupData = try? Data(contentsOf: backupPlistURL) else {
            statusMessage = "No backup found to restore."
            return
        }

        isBusy = true
        statusMessage = "Restoring pristine MobileGestalt plist..."
        defer { isBusy = false }

        guard let token = acquireSandboxAccess() else { return }
        defer { releaseSandboxAccess(access: token.access) }

        let plistURL = URL(fileURLWithPath: token.targetPath)

        do {
            try writeInPlace(data: backupData, to: token.targetPath)
            if let readback = try? Data(contentsOf: plistURL), readback == backupData {
                statusMessage = "Restored successfully to factory state! Respring now."
            } else {
                statusMessage = "Warning: Restore verification mismatch."
            }
        } catch {
            statusMessage = "Restore write failed: \(error.localizedDescription)"
        }
    }
}
