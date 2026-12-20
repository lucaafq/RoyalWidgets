import SwiftUI

// Shared by the app AND the widget extension.

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

enum Royal {
    /// Dark royal blue – used for quote text on frosted glass.
    static let deep = Color(hex: 0x0B2A9B)
    /// Rich royal blue.
    static let base = Color(hex: 0x1F46D6)
    /// Classic royal blue (#4169E1).
    static let bright = Color(hex: 0x4169E1)
    /// Pale ice blue – text on dark glass.
    static let ice = Color(hex: 0xDCE6FF)
    /// Almost-black navy.
    static let night = Color(hex: 0x050B2E)
}
