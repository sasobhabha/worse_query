//
//  Tweak.swift
//  worse_query / Gester
//

import Foundation
import UIKit

// MARK: - Platform Gating

enum TweakPlatform: Equatable {
    case all
    case iOSOnly
    case iPadOSOnly

    func matches(_ idiom: UIUserInterfaceIdiom) -> Bool {
        switch self {
        case .all: return true
        case .iOSOnly: return idiom == .phone
        case .iPadOSOnly: return idiom == .pad
        }
    }
}

// MARK: - Categories

enum TweakCategory: String, CaseIterable, Identifiable {
    case display = "Display"
    case device = "Device"
    case system = "System"
    case liquidGlass = "Liquid Glass"
    case ipad = "iPadOS"
    case ai = "Intelligence"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .display: return "display"
        case .device: return "iphone"
        case .system: return "gearshape.2.fill"
        case .liquidGlass: return "drop.fill"
        case .ipad: return "ipad"
        case .ai: return "sparkles"
        }
    }
}

// MARK: - Values

enum MGValue: Equatable {
    case int(Int)
    case bool(Bool)
    case string(String)
    case intArray([Int])
    case remove
    case keepCurrent

    var plistObject: Any {
        switch self {
        case .int(let v): return v
        case .bool(let v): return v
        case .string(let v): return v
        case .intArray(let v): return v
        case .remove, .keepCurrent: return NSNull()
        }
    }

    var displayString: String {
        switch self {
        case .int(let v): return "\(v)"
        case .bool(let v): return v ? "true" : "false"
        case .string(let v): return "\"\(v)\""
        case .intArray(let v): return "\(v)"
        case .remove: return "[Remove Key]"
        case .keepCurrent: return "[Keep Current]"
        }
    }
}

// MARK: - Modifications

struct GestaltModification: Equatable {
    let key: String
    let subkey: String?
    let value: MGValue
    var isPicker: Bool = false
    var cacheDataKey: String? = nil
    var cacheDataDisabledValue: Int? = nil
}

// MARK: - Inline Detail Editors

enum TweakDetail: Equatable {
    case picker(options: [String])
    case textField(placeholder: String, keyboard: TextFieldKind)
}

enum TextFieldKind: Equatable {
    case plain
    case numeric
}

// MARK: - Tweak Model

struct Tweak: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let category: TweakCategory
    let symbol: String
    let isRisky: Bool
    let notes: String?

    var isEnabled: Bool = false
    var detail: TweakDetail?
    var selectedIndex: Int = 0
    var textValue: String = ""
    var pickerValues: [MGValue] = []

    var requiresCacheDataPatch: Bool = false
    var platform: TweakPlatform = .all

    let modifications: [GestaltModification]
}
