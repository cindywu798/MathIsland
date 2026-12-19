import SwiftUI

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

enum AppTheme {
    static let canvas = Color(hex: 0xF5F8FC)
    static let card = Color.white
    static let border = Color(hex: 0xE2EAF2)
    static let textPrimary = Color(hex: 0x1E293B)
    static let textSecondary = Color(hex: 0x64748B)

    static let green = Color(hex: 0x58CC02)
    static let greenDeep = Color(hex: 0x46A302)
    static let orange = Color(hex: 0xFF8A2B)
    static let orangeDeep = Color(hex: 0xDC6B0E)
    static let sky = Color(hex: 0x1CB0F6)
    static let skyDeep = Color(hex: 0x1289C8)
    static let gold = Color(hex: 0xFFC800)
    static let goldDeep = Color(hex: 0xD99E00)
    static let coral = Color(hex: 0xFF4B4B)
    static let coralDeep = Color(hex: 0xD63636)
    static let violet = Color(hex: 0x8E5BFF)
    static let violetDeep = Color(hex: 0x6A38D9)
}

/// Tactile 3D extruded button style inspired by modern kids learning games.
struct ChunkyButtonStyle: ButtonStyle {
    let fill: Color
    let shadow: Color
    var foreground: Color = .white
    var cornerRadius: CGFloat = 18
    var depth: CGFloat = 5

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .foregroundColor(foreground)
            .padding(.vertical, 14)
            .padding(.horizontal, 18)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(shadow)
                        .offset(y: configuration.isPressed ? 1 : depth)
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(fill)
                        .offset(y: configuration.isPressed ? depth - 1 : 0)
                }
            )
            .padding(.bottom, depth)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct IslandCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 22
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppTheme.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(AppTheme.border, lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
            )
    }
}

extension View {
    func islandCard(cornerRadius: CGFloat = 22, padding: CGFloat = 16) -> some View {
        modifier(IslandCardModifier(cornerRadius: cornerRadius, padding: padding))
    }
}
