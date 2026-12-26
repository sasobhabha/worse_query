//
//  CustomTweak.swift
//  worse_query / Gester
//

import Foundation

enum CustomMGType: String, CaseIterable, Identifiable {
    case integer = "Integer"
    case boolean = "Boolean"
    case string = "String"
    case remove = "Remove Key"

    var id: String { rawValue }
}

struct CustomMGKey: Identifiable, Codable, Equatable {
    var id: String { key + (subkey ?? "") }
    var key: String
    var subkey: String?
    var type: String
    var rawValue: String
    var isEnabled: Bool

    func toModification() -> GestaltModification? {
        guard !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let cleanKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanSubkey = subkey?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false ? subkey!.trimmingCharacters(in: .whitespacesAndNewlines) : nil

        let mgVal: MGValue
        switch type {
        case "Integer":
            mgVal = .int(Int(rawValue) ?? 0)
        case "Boolean":
            let b = (rawValue.lowercased() == "true" || rawValue == "1")
            mgVal = .bool(b)
        case "Remove Key":
            mgVal = .remove
        default:
            mgVal = .string(rawValue)
        }

        return GestaltModification(key: cleanKey, subkey: cleanSubkey, value: mgVal)
    }
}
