import SwiftUI

private enum Page: String, CaseIterable, Identifiable {
    case quotes = "Quotes"
    case widgets = "Widgets"
    case theme = "Theme"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .quotes: return "quote.opening"
        case .widgets: return "square.grid.2x2"
        case .theme: return "paintpalette"
        }
    }
}

struct ContentView: View {
    @State private var page: Page = .quotes
    @StateObject private var theme = ThemeManager()

    var body: some View {
        ZStack {
            // Deep royal blue tint over the blur.
            LinearGradient(
                colors: [Royal.base.opacity(0.35), Royal.night.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            HStack(spacing: 20) {
                sidebar
                Group {
                    switch page {
                    case .quotes: QuotesPage()
                    case .widgets: WidgetsPage()
                    case .theme: ThemePage(theme: theme)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(24)
            .padding(.top, 12)
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Royal")
                .font(ScriptFont.font(34))
                .foregroundStyle(Royal.ice)
                .padding(.bottom, 12)

            ForEach(Page.allCases) { item in
                Button {
                    page = item
                } label: {
                    Label(item.rawValue, systemImage: item.icon)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(page == item ? Royal.bright.opacity(0.35) : .clear)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(page == item ? .white : Royal.ice.opacity(0.7))
            }
            Spacer()
        }
        .frame(width: 170)
    }
}

// MARK: - Glass card (real Liquid Glass on macOS 26, material fallback before)

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: Content

    private var fallback: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.18), lineWidth: 1)
            )
    }

    @ViewBuilder
    var body: some View {
        let padded = content.padding(28)
        #if compiler(>=6.2)
        if #available(macOS 26, *) {
            padded.glassEffect(.regular.tint(Royal.base.opacity(0.25)), in: .rect(cornerRadius: 24))
        } else {
            padded.background(fallback)
        }
        #else
        padded.background(fallback)
        #endif
    }
}

// MARK: - Pages

private struct QuotesPage: View {
    @State private var topic: QuoteTopic? = nil
    @State private var quote = QuoteLibrary.random(topic: nil)

    var body: some View {
        VStack(spacing: 20) {
            GlassCard {
                VStack(spacing: 18) {
                    Text(quote.topic.title.uppercased())
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(3)
                        .foregroundStyle(Royal.ice.opacity(0.6))

                    Text(quote.text)
                        .font(ScriptFont.font(44))
                        .foregroundStyle(Royal.ice)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.5)
                        .frame(maxWidth: .infinity, minHeight: 180)
                }
            }

            HStack {
                Picker("", selection: $topic) {
                    Text("All").tag(QuoteTopic?.none)
                    ForEach(QuoteTopic.allCases) { Text($0.title).tag(QuoteTopic?.some($0)) }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 320)
                .onChange(of: topic) { _, newValue in
                    quote = QuoteLibrary.random(topic: newValue)
                }

                Spacer()

                Button("Next quote") {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        quote = QuoteLibrary.random(topic: topic, excluding: quote)
                    }
                }
                .keyboardShortcut(.space, modifiers: [])
            }
        }
    }
}

private struct WidgetsPage: View {
    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Add your widgets")
                    .font(ScriptFont.font(34))
                    .foregroundStyle(Royal.ice)

                step("1", "Right-click the desktop and choose Edit Widgets.")
                step("2", "Search for “Royal” and drag Quote, Clock or Weather onto the desktop.")
                step("3", "Right-click a widget → Edit to pick the category, city or glass style.")
                step("4", "For the royal blue to stay visible: System Settings → Desktop & Dock → Widget style → Full-color.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func step(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 12, weight: .bold))
                .frame(width: 22, height: 22)
                .background(Circle().fill(Royal.bright.opacity(0.4)))
            Text(text)
                .foregroundStyle(Royal.ice.opacity(0.85))
        }
    }
}

private struct ThemePage: View {
    @ObservedObject var theme: ThemeManager

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("Royal Blue theme")
                    .font(ScriptFont.font(34))
                    .foregroundStyle(Royal.ice)

                Text("Optional. Switches your Mac to Dark Mode, sets the blue accent color and a dark royal-blue wallpaper. Your previous settings are saved, so you can restore them at any time.")
                    .foregroundStyle(Royal.ice.opacity(0.8))

                HStack {
                    Button(theme.isApplied ? "Re-apply" : "Apply theme") { theme.apply() }
                        .buttonStyle(.borderedProminent)
                        .tint(Royal.bright)

                    Button("Restore previous") { theme.restore() }
                        .disabled(!theme.isApplied)
                }

                if !theme.message.isEmpty {
                    Text(theme.message)
                        .font(.callout)
                        .foregroundStyle(Royal.ice.opacity(0.65))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    ContentView()
        .frame(width: 900, height: 600)
}
