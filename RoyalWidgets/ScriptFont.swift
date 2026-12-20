import SwiftUI
import AppKit

// Shared by the app AND the widget extension.
//
// Uses "Gustavo Autograph" if it is installed on the Mac (or bundled in the app).
// If not, it falls back to Snell Roundhand, a similar script font that ships with macOS.
//
// If your Gustavo Autograph has a different PostScript name, open Font Book,
// select the font, press Cmd+I, and put the "PostScript name" FIRST in this list.

enum ScriptFont {
    static let candidates = [
        "GustavoAutograph",
        "Gustavo Autograph",
        "Gustavo-Autograph",
        "SnellRoundhand",      // built into macOS
        "SavoyeLetPlain",      // built into macOS
        "Apple-Chancery"       // built into macOS
    ]

    static let resolvedName: String? = {
        for name in candidates where NSFont(name: name, size: 12) != nil {
            return name
        }
        return nil
    }()

    static func font(_ size: CGFloat) -> Font {
        if let name = resolvedName {
            return .custom(name, size: size)
        }
        return .system(size: size, design: .serif).italic()
    }
}
