import SwiftUI

// MARK: - Design System
// "Dark Forest Athletic Minimal" — deep green canvas, single vivid green accent,
// monospaced digits for telemetry, line-based motifs.

extension Color {
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        let r, g, b, a: Double
        switch s.count {
        case 8:
            r = Double((v >> 24) & 0xFF) / 255
            g = Double((v >> 16) & 0xFF) / 255
            b = Double((v >> 8) & 0xFF) / 255
            a = Double(v & 0xFF) / 255
        default:
            r = Double((v >> 16) & 0xFF) / 255
            g = Double((v >> 8) & 0xFF) / 255
            b = Double(v & 0xFF) / 255
            a = 1
        }
        self.init(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

enum Palette {
    static let bg          = Color(hex: "0B1410")
    static let surface     = Color(hex: "13201A")
    static let surface2    = Color(hex: "1B2E23")
    static let surface3    = Color(hex: "23392C")
    static let border      = Color(hex: "2A4234")
    static let borderStrong = Color(hex: "365240")

    static let accent      = Color(hex: "5BE38A")   // vivid spring green
    static let accentDim   = Color(hex: "3FBF6E")
    static let accentDeep  = Color(hex: "16432C")   // accent tint surface

    static let text        = Color(hex: "EAF3EC")
    static let textMuted   = Color(hex: "8FA896")
    static let textFaint   = Color(hex: "5E7567")

    static let danger      = Color(hex: "E5614B")
}

enum Metric {
    static let radiusCard: CGFloat = 18
    static let radiusButton: CGFloat = 14
    static let radiusSheet: CGFloat = 26
}

// MARK: - Typography helpers

extension Font {
    static func display(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .default) }
    static func mono(_ size: CGFloat, _ weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

// MARK: - Reusable view modifiers

struct CardSurface: ViewModifier {
    var padding: CGFloat = 16
    var fill: Color = Palette.surface
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Metric.radiusCard, style: .continuous)
                    .stroke(Palette.border, lineWidth: 1)
            )
    }
}

extension View {
    func card(padding: CGFloat = 16, fill: Color = Palette.surface) -> some View {
        modifier(CardSurface(padding: padding, fill: fill))
    }

    /// Uppercase tracked label used for section eyebrows / telemetry tags.
    func eyebrow() -> some View {
        self
            .font(.mono(11, .semibold))
            .tracking(1.6)
            .textCase(.uppercase)
            .foregroundStyle(Palette.textFaint)
    }
}

// MARK: - Primary button style

struct AccentButtonStyle: ButtonStyle {
    var fullWidth: Bool = true
    var enabled: Bool = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(enabled ? Palette.bg : Palette.textFaint)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, 15)
            .padding(.horizontal, fullWidth ? 0 : 22)
            .background(enabled ? Palette.accent : Palette.surface3)
            .clipShape(RoundedRectangle(cornerRadius: Metric.radiusButton, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct GhostButtonStyle: ButtonStyle {
    var fullWidth: Bool = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Palette.text)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .padding(.vertical, 15)
            .padding(.horizontal, fullWidth ? 0 : 22)
            .background(Palette.surface2)
            .clipShape(RoundedRectangle(cornerRadius: Metric.radiusButton, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Metric.radiusButton, style: .continuous)
                    .stroke(Palette.border, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
