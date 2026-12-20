import SwiftUI
import AppKit
import Combine
/// Optional "Royal Blue" system look.
///
/// macOS does not allow a custom RGB accent color, so this applies the closest real combination:
///   1. Dark Mode
///   2. Blue accent color
///   3. A generated dark royal-blue wallpaper
/// The previous settings are saved first, so "Restore" puts everything back.
///
/// Requires the app to run WITHOUT App Sandbox (see README).
@MainActor
final class ThemeManager: ObservableObject {
    @Published private(set) var isApplied: Bool
    @Published var message: String = ""

    private let store = UserDefaults.standard

    init() {
        isApplied = UserDefaults.standard.bool(forKey: "royal.applied")
    }

    // MARK: Public

    func apply() {
        if !isApplied { saveBackup() }

        setDarkMode(true)
        run("/usr/bin/defaults", ["write", "-g", "AppleAccentColor", "-int", "4"])
        run("/usr/bin/defaults", ["write", "-g", "AppleAquaColorVariant", "-int", "1"])
        notifyColorChange()

        if let url = makeWallpaper() {
            for screen in NSScreen.screens {
                try? NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [:])
            }
        }

        isApplied = true
        store.set(true, forKey: "royal.applied")
        if message.isEmpty { message = "Royal Blue theme applied." }
    }

    func restore() {
        setDarkMode(store.bool(forKey: "royal.backup.dark"))

        if let accent = store.string(forKey: "royal.backup.accent") {
            run("/usr/bin/defaults", ["write", "-g", "AppleAccentColor", "-int", accent])
        } else {
            run("/usr/bin/defaults", ["delete", "-g", "AppleAccentColor"])
        }
        if let variant = store.string(forKey: "royal.backup.variant") {
            run("/usr/bin/defaults", ["write", "-g", "AppleAquaColorVariant", "-int", variant])
        } else {
            run("/usr/bin/defaults", ["delete", "-g", "AppleAquaColorVariant"])
        }
        notifyColorChange()

        let saved = store.stringArray(forKey: "royal.backup.wallpapers") ?? []
        for (index, screen) in NSScreen.screens.enumerated() where index < saved.count {
            if let url = URL(string: saved[index]) {
                try? NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [:])
            }
        }

        isApplied = false
        store.set(false, forKey: "royal.applied")
        message = "Previous theme restored."
    }

    // MARK: Backup

    private func saveBackup() {
        store.set(store.string(forKey: "AppleInterfaceStyle") == "Dark", forKey: "royal.backup.dark")

        let accent = run("/usr/bin/defaults", ["read", "-g", "AppleAccentColor"])
        store.set(accent.status == 0 ? accent.output : nil, forKey: "royal.backup.accent")

        let variant = run("/usr/bin/defaults", ["read", "-g", "AppleAquaColorVariant"])
        store.set(variant.status == 0 ? variant.output : nil, forKey: "royal.backup.variant")

        let wallpapers = NSScreen.screens.compactMap {
            NSWorkspace.shared.desktopImageURL(for: $0)?.absoluteString
        }
        store.set(wallpapers, forKey: "royal.backup.wallpapers")
    }

    // MARK: System helpers

    private func setDarkMode(_ on: Bool) {
        let source = """
        tell application "System Events"
            tell appearance preferences to set dark mode to \(on ? "true" : "false")
        end tell
        """
        var error: NSDictionary?
        NSAppleScript(source: source)?.executeAndReturnError(&error)
        if error != nil {
            message = "Allow RoyalQuotes to control System Events: System Settings → Privacy & Security → Automation."
        }
    }

    private func notifyColorChange() {
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name("AppleColorPreferencesChangedNotification"),
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )
    }

    @discardableResult
    private func run(_ path: String, _ arguments: [String]) -> (status: Int32, output: String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        do { try process.run() } catch { return (-1, "") }
        process.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let text = String(data: data, encoding: .utf8) ?? ""
        return (process.terminationStatus, text.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    // MARK: Wallpaper

    private func makeWallpaper() -> URL? {
        let size = NSSize(width: 3840, height: 2400)
        let image = NSImage(size: size)
        image.lockFocus()

        let gradient = NSGradient(colors: [
            NSColor(srgbRed: 0.01, green: 0.02, blue: 0.12, alpha: 1),
            NSColor(srgbRed: 0.04, green: 0.14, blue: 0.55, alpha: 1),
            NSColor(srgbRed: 0.02, green: 0.05, blue: 0.24, alpha: 1)
        ])
        gradient?.draw(in: NSRect(origin: .zero, size: size), angle: -35)

        // Soft glow, top right.
        let glow = NSGradient(colors: [
            NSColor(srgbRed: 0.25, green: 0.41, blue: 0.88, alpha: 0.35),
            NSColor(srgbRed: 0.25, green: 0.41, blue: 0.88, alpha: 0)
        ])
        glow?.draw(
            fromCenter: NSPoint(x: size.width * 0.8, y: size.height * 0.85), radius: 0,
            toCenter: NSPoint(x: size.width * 0.8, y: size.height * 0.85), radius: size.width * 0.5,
            options: []
        )
        image.unlockFocus()

        guard
            let tiff = image.tiffRepresentation,
            let rep = NSBitmapImageRep(data: tiff),
            let png = rep.representation(using: .png, properties: [:])
        else { return nil }

        let folder = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("RoyalQuotes", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let url = folder.appendingPathComponent("royal-wallpaper.png")
        do {
            try png.write(to: url)
            return url
        } catch {
            return nil
        }
    }
}
