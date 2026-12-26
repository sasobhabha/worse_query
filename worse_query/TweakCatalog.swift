//
//  TweakCatalog.swift
//  worse_query / Gester
//

import Foundation
import UIKit

enum TweakCatalog {

    static let allTweaks: [Tweak] = [
        // MARK: - Display Tweaks
        Tweak(
            id: "dynamic-island",
            title: "Dynamic Island",
            subtitle: "Force the Dynamic Island capability bit on any device.",
            category: .display,
            symbol: "rectangle.inset.filled",
            isRisky: false,
            notes: "Best paired with an appropriate Device Artwork Subtype.",
            modifications: [
                GestaltModification(key: "YlEtTtHlNesRBMal1CqRaA", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "aod",
            title: "Always-On Display",
            subtitle: "Enable Always-On Display settings & lock screen rendering.",
            category: .display,
            symbol: "sun.max.fill",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "2OOJf1VhaM7NxfRok3HbWQ", subkey: nil, value: .int(1)),
                GestaltModification(key: "j8/Omm6s1lsmTDFsXjsBfA", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "aod-vibrancy",
            title: "AOD Vibrancy",
            subtitle: "Enable the Always-On Display vibrancy effect layer.",
            category: .display,
            symbol: "sparkles",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "ykpu7qyhqFweVMKtxNylWA", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "pwm",
            title: "Pulse Width Modulation",
            subtitle: "Advertise Pulse Width Modulation display dimming support.",
            category: .display,
            symbol: "waveform",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "6IejgN+1Fmu5/QrZFOIeNw", subkey: nil, value: .int(1))
            ]
        ),

        // MARK: - Device Tweaks
        Tweak(
            id: "model-name",
            title: "Device Model Name",
            subtitle: "Change the marketed model name shown in Settings > About.",
            category: .device,
            symbol: "iphone",
            isRisky: false,
            notes: "Purely cosmetic marketing name displayed in About settings.",
            detail: .textField(placeholder: "e.g. iPhone 17 Ultra", keyboard: .plain),
            modifications: [
                GestaltModification(key: "oPeik/9e8lQWMszEjbPzng",
                                    subkey: "ArtworkDeviceProductDescription",
                                    value: .string(""))
            ]
        ),
        Tweak(
            id: "device-subtype",
            title: "Device Artwork Subtype",
            subtitle: "Report a specific device artwork subtype for UI geometry.",
            category: .device,
            symbol: "iphone.gen3",
            isRisky: true,
            notes: "Changes screen bounds/cutout geometry. Select None (0) to disable Dynamic Island pill.",
            detail: .picker(options: [
                "Original (Keep Current)",
                "None / Disable Island (0)",
                "iPhone 14 Pro (2436)",
                "iPhone 14 Pro Max (2796)",
                "iPhone 15 Pro Max (2976)",
                "iPhone 16 Pro (2622)",
                "iPhone 16 Pro Max (2868)",
                "iPhone Air (2736)"
            ]),
            selectedIndex: 0,
            pickerValues: [
                .keepCurrent,
                .int(0),
                .int(2436),
                .int(2796),
                .int(2976),
                .int(2622),
                .int(2868),
                .int(2736)
            ],
            modifications: [
                GestaltModification(key: "oPeik/9e8lQWMszEjbPzng",
                                    subkey: "ArtworkDeviceSubType",
                                    value: .keepCurrent,
                                    isPicker: true)
            ]
        ),
        Tweak(
            id: "product-type",
            title: "ProductType Spoof",
            subtitle: "Spoof hardware identifier (e.g. for Apple Intelligence eligibility).",
            category: .device,
            symbol: "cpu",
            isRisky: true,
            notes: "Spoofs the hardware product type reported to system daemons.",
            detail: .picker(options: [
                "Default (Real Model)",
                "iPhone 15 Pro (iPhone16,1)",
                "iPhone 15 Pro Max (iPhone16,2)",
                "iPhone 16 (iPhone17,3)",
                "iPhone 16 Plus (iPhone17,4)",
                "iPhone 16 Pro (iPhone17,1)",
                "iPhone 16 Pro Max (iPhone17,2)",
                "iPhone 17 (iPhone18,3)",
                "iPhone 17 Pro (iPhone18,1)",
                "iPhone 17 Pro Max (iPhone18,2)",
                "iPhone Air (iPhone18,4)"
            ]),
            selectedIndex: 0,
            pickerValues: [
                .remove,
                .string("iPhone16,1"),
                .string("iPhone16,2"),
                .string("iPhone17,3"),
                .string("iPhone17,4"),
                .string("iPhone17,1"),
                .string("iPhone17,2"),
                .string("iPhone18,3"),
                .string("iPhone18,1"),
                .string("iPhone18,2"),
                .string("iPhone18,4")
            ],
            modifications: [
                GestaltModification(key: "h9jDsbgj7xIVeIQ8S3/X3Q",
                                    subkey: nil,
                                    value: .remove,
                                    isPicker: true)
            ]
        ),

        // MARK: - System Tweaks
        Tweak(
            id: "boot-chime",
            title: "Startup Boot Chime",
            subtitle: "Enable macOS-style startup chime audio on boot.",
            category: .system,
            symbol: "music.note",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "QHxt+hGLaBPbQJbXiUJX3w", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "charge-limit",
            title: "80% Charge Limit",
            subtitle: "Expose the 80% maximum battery charging limit menu.",
            category: .system,
            symbol: "battery.75percent",
            isRisky: false,
            notes: "Allows setting battery charging threshold to prolong cell lifespan.",
            modifications: [
                GestaltModification(key: "37NVydb//GP/GrhuTN+exg", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "collision-sos",
            title: "Collision SOS / Crash Detection",
            subtitle: "Reveal the Crash Detection menu in Emergency SOS settings.",
            category: .system,
            symbol: "car.side.fill",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "HCzWusHQwZDea6nNhaKndw", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "tap-to-wake",
            title: "Tap to Wake",
            subtitle: "Enable Tap to Wake screen capability (useful on iPhone SE).",
            category: .system,
            symbol: "hand.tap.fill",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "yZf3GTRMGTuwSV/lD7Cagw", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "iphone-16-settings",
            title: "iPhone 16 Camera Control Panes",
            subtitle: "Expose Camera Control settings pane.",
            category: .system,
            symbol: "button.programmable",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "CwvKxM2cEogD3p+HYgaW0Q", subkey: nil, value: .int(1)),
                GestaltModification(key: "oOV1jhJbdV3AddkcCg0AEA", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "parallax",
            title: "Disable Wallpaper Parallax",
            subtitle: "Disable lock/home screen wallpaper parallax motion.",
            category: .system,
            symbol: "square.3.layers.3d.slash",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "UIParallaxCapability", subkey: nil, value: .int(0))
            ]
        ),
        Tweak(
            id: "stage-manager",
            title: "Stage Manager Support",
            subtitle: "Advertise Stage Manager capability to SpringBoard.",
            category: .system,
            symbol: "macwindow",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "qeaj75wk3HF4DwQ8qbIi7g", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "shutter-sound",
            title: "Mute Shutter Sound (Region Bypass)",
            subtitle: "Spoof US regulatory region (LL/A) to lift camera shutter sound enforcement.",
            category: .system,
            symbol: "speaker.slash.fill",
            isRisky: false,
            notes: "Overrides regional restrictions that mandate audible camera shutter sounds (Japan/Korea).",
            modifications: [
                GestaltModification(key: "h63QSdBCiT/z0WU6rdQv6Q", subkey: nil, value: .string("US")),
                GestaltModification(key: "zHeENZu+wbg7PUprwNwBWg", subkey: nil, value: .string("LL/A"))
            ]
        ),
        Tweak(
            id: "pencil-settings",
            title: "Apple Pencil Settings",
            subtitle: "Reveal the Apple Pencil configuration panel in Settings.",
            category: .system,
            symbol: "pencil.tip",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "yhHcB0iH0d1XzPO/CFd3ow", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "action-button",
            title: "Action Button Settings",
            subtitle: "Reveal the Action Button settings pane.",
            category: .system,
            symbol: "button.horizontal.top.press.fill",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "cT44WE1EohiwRzhsZ8xEsw", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "metal-hud",
            title: "Internal Install (Metal HUD)",
            subtitle: "Mark OS build as internal to enable the Metal Performance HUD anywhere.",
            category: .system,
            symbol: "wrench.and.screwdriver.fill",
            isRisky: false,
            notes: "Enables Metal graphics diagnostics and developer debugging overlays.",
            modifications: [
                GestaltModification(key: "EqrsVvjcYDdxHBiQmGhAWw", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "internal-features",
            title: "Internal Features & Settings",
            subtitle: "Expose internal settings bundles and diagnostic toggles.",
            category: .system,
            symbol: "ant.fill",
            isRisky: true,
            notes: "Writes internal flags into CacheExtra and CacheData.",
            modifications: [
                GestaltModification(key: "EqrsVvjcYDdxHBiQmGhAWw", subkey: nil, value: .int(1),
                                    cacheDataKey: "EqrsVvjcYDdxHBiQmGhAWw", cacheDataDisabledValue: 0),
                GestaltModification(key: "Oji6HRoPi7rH7HPdWVakuw", subkey: nil, value: .int(1),
                                    cacheDataKey: "Oji6HRoPi7rH7HPdWVakuw", cacheDataDisabledValue: 0),
                GestaltModification(key: "LBJfwOEzExRxzlAnSuI7eg", subkey: nil, value: .int(1),
                                    cacheDataKey: "LBJfwOEzExRxzlAnSuI7eg", cacheDataDisabledValue: 0)
            ]
        ),
        Tweak(
            id: "srd-mode",
            title: "Security Research Device Mode",
            subtitle: "Advertise Security Research Device environment.",
            category: .system,
            symbol: "lock.shield.fill",
            isRisky: true,
            notes: "Sets the SRD flag in MobileGestalt.",
            modifications: [
                GestaltModification(key: "XYlJKKkj2hztRP1NWWnhlw", subkey: nil, value: .int(1))
            ]
        ),

        // MARK: - Liquid Glass Tweaks
        Tweak(
            id: "liquid-glass-lowpower",
            title: "Liquid Glass Low Power",
            subtitle: "Force low power rendering profile for Liquid Glass materials.",
            category: .liquidGlass,
            symbol: "drop.fill",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "SAGvsp6O6kAQ4fEfDJpC4Q", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "liquid-glass-full",
            title: "Liquid Glass Full Fidelity",
            subtitle: "Force high fidelity multi-pass blur and glass rendering.",
            category: .liquidGlass,
            symbol: "drop.halffull",
            isRisky: false,
            notes: nil,
            modifications: [
                GestaltModification(key: "SAGvsp6O6kAQ4fEfDJpC4Q", subkey: nil, value: .int(0))
            ]
        ),

        // MARK: - iPadOS Tweaks
        Tweak(
            id: "ipados-mode",
            title: "iPadOS Mode on iPhone",
            subtitle: "Spoof iPadOS capabilities and multitasking on an iPhone.",
            category: .ipad,
            symbol: "ipad",
            isRisky: true,
            notes: "Experimental. Do not use with alphanumeric passcode. Always backed up before apply.",
            requiresCacheDataPatch: true,
            platform: .iOSOnly,
            modifications: [
                GestaltModification(key: "mG0AnH/Vy1veoqoLRAIgTA", subkey: nil, value: .int(1)),
                GestaltModification(key: "UCG5MkVahJxG1YULbbd5Bg", subkey: nil, value: .int(1)),
                GestaltModification(key: "ZYqko/XM5zD3XBfN5RmaXA", subkey: nil, value: .int(1)),
                GestaltModification(key: "nVh/gwNpy7Jv1NOk00CMrw", subkey: nil, value: .int(1)),
                GestaltModification(key: "uKc7FPnEO++lVhHWHFlGbQ", subkey: nil, value: .int(1))
            ]
        ),
        Tweak(
            id: "allow-ipad-apps",
            title: "Allow iPad Apps on iPhone",
            subtitle: "Permit installing iPad-only binaries onto iPhone.",
            category: .ipad,
            symbol: "apps.iphone",
            isRisky: false,
            notes: nil,
            platform: .iOSOnly,
            modifications: [
                GestaltModification(key: "9MZ5AdH43csAUajl/dU+IQ", subkey: nil, value: .intArray([1, 2]))
            ]
        )
    ]

    static func available(for idiom: UIUserInterfaceIdiom = UIDevice.current.userInterfaceIdiom) -> [Tweak] {
        allTweaks.filter { $0.platform.matches(idiom) }
    }
}
