//
//  CacheDataPatcher.swift
//  worse_query / Gester
//

import Foundation
import Darwin
import MachO

enum CacheDataPatcher {

    enum PatcherError: LocalizedError {
        case tooShort
        case patternNotFound
        case offsetUnavailable(String)

        var errorDescription: String? {
            switch self {
            case .tooShort:
                return "CacheData buffer is too small for patching."
            case .patternNotFound:
                return "The binary patch pattern was not identified in CacheData."
            case .offsetUnavailable(let key):
                return "Could not resolve dynamic offset for key '\(key)' in libMobileGestalt."
            }
        }
    }

    private static var cachedOffsets: [String: Int] = [:]

    static func offset(for key: String) -> Int {
        if let cached = cachedOffsets[key] {
            return cached
        }

        let libMG = "/usr/lib/libMobileGestalt.dylib"
        _ = dlopen(libMG, RTLD_GLOBAL)

        var header: UnsafePointer<mach_header_64>?
        for i in 0..<_dyld_image_count() {
            if let imgName = _dyld_get_image_name(i), String(cString: imgName).contains("libMobileGestalt") {
                header = unsafeBitCast(_dyld_get_image_header(i), to: UnsafePointer<mach_header_64>.self)
                break
            }
        }
        guard let hdr = header else {
            cachedOffsets[key] = 0
            return 0
        }

        var textSize = 0
        guard let cstring = getsectiondata(hdr, "__TEXT", "__cstring", &textSize) else {
            cachedOffsets[key] = 0
            return 0
        }
        let cstr = cstring.withMemoryRebound(to: CChar.self, capacity: textSize) { $0 }

        var keyPtr = cstr
        while Int(keyPtr - cstr) < textSize {
            if String(cString: keyPtr) == key { break }
            keyPtr += strlen(keyPtr) + 1
        }

        var constSize = 0
        var ptr = getsectiondata(hdr, "__AUTH_CONST", "__const", &constSize)?
            .withMemoryRebound(to: UInt.self, capacity: constSize / 8) { $0 }
        if ptr == nil {
            ptr = getsectiondata(hdr, "__DATA_CONST", "__const", &constSize)?
                .withMemoryRebound(to: UInt.self, capacity: constSize / 8) { $0 }
        }
        guard let validPtr = ptr else {
            cachedOffsets[key] = 0
            return 0
        }

        for i in 0..<(constSize / 8) {
            if validPtr[i] == UInt(bitPattern: keyPtr) {
                let off = Int((validPtr.advanced(by: i).withMemoryRebound(to: UInt16.self, capacity: 1) { $0[0x9a / 2] }) << 3)
                cachedOffsets[key] = off
                return off
            }
        }

        cachedOffsets[key] = 0
        return 0
    }

    static func set(_ value: Int, forKey key: String, in data: inout Data) throws {
        let off = offset(for: key)
        guard off > 0, off + MemoryLayout<Int64>.size <= data.count else {
            throw PatcherError.offsetUnavailable(key)
        }

        var little = Int64(value).littleEndian
        data.withUnsafeMutableBytes { raw in
            guard let base = raw.baseAddress else { return }
            withUnsafeBytes(of: &little) { bytes in
                for (i, byte) in bytes.enumerated() {
                    base.assumingMemoryBound(to: UInt8.self).advanced(by: off + i).pointee = byte
                }
            }
        }
    }

    static func applyIPadOSPatch(to data: Data) throws -> Data {
        let off = offset(for: "mtrAoWJ3gsq+I90ZnQ0vQw")
        if off > 0, off + MemoryLayout<Int64>.size <= data.count {
            var out = data
            try set(3, forKey: "mtrAoWJ3gsq+I90ZnQ0vQw", in: &out)
            return out
        }
        return try legacySlicePatch(to: data)
    }

    private static func legacySlicePatch(to data: Data) throws -> Data {
        let hex = data.map { String(format: "%02x", $0) }.joined()
        let sliceStart = 1616
        let sliceLength = 200
        guard hex.count > sliceStart + sliceLength else { throw PatcherError.tooShort }

        let startIdx = hex.index(hex.startIndex, offsetBy: sliceStart)
        let endIdx = hex.index(startIdx, offsetBy: sliceLength)
        let window = String(hex[startIdx..<endIdx])

        guard let regex = try? NSRegularExpression(pattern: "0+(?:5555)*([0-9a-f]{4})") else {
            throw PatcherError.patternNotFound
        }

        var foundOffset: Int?
        let nsWindow = window as NSString
        regex.enumerateMatches(in: window, options: [], range: NSRange(location: 0, length: nsWindow.length)) { match, _, stop in
            guard let match = match else { return }
            let cap = match.range(at: 1)
            if cap.location != NSNotFound {
                let captured = nsWindow.substring(with: cap)
                if captured.filter({ $0 != "0" }).count >= 3 {
                    foundOffset = sliceStart + cap.location
                    stop.pointee = true
                }
            }
        }

        guard let offset = foundOffset else { throw PatcherError.patternNotFound }
        let loffset = offset - 67
        var chars = Array(hex)
        guard loffset > 0, loffset < chars.count else { throw PatcherError.patternNotFound }

        chars[loffset] = "3"
        let rebuilt = String(chars)

        var resultBytes = Data()
        resultBytes.reserveCapacity(rebuilt.count / 2)
        var i = rebuilt.startIndex
        while i < rebuilt.endIndex {
            let next = rebuilt.index(after: i)
            if let byte = UInt8(rebuilt[i...next], radix: 16) {
                resultBytes.append(byte)
            }
            i = rebuilt.index(after: next)
        }
        return resultBytes
    }
}
