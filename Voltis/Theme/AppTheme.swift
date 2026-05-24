import SwiftUI

// MARK: - Voltis Design System
// Primary palette: Deep Green #004643 + Cream #F0EDE5
// Accent: Soft green highlights, glassmorphism, rounded premium UI

struct VoltisTheme {

    // MARK: Brand Colors
    static let deepGreen     = Color(hex: "#004643")
    static let cream         = Color(hex: "#F0EDE5")
    static let accentGreen   = Color(hex: "#00A896")
    static let softGreen     = Color(hex: "#52B69A")
    static let paleGreen     = Color(hex: "#B7E4C7")
    static let charcoal      = Color(hex: "#1A1A2E")
    static let warmGray      = Color(hex: "#8A8A8A")
    static let lightGray     = Color(hex: "#E8E5DD")

    // MARK: Semantic Colors (adaptive)
    static func background(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? charcoal : cream
    }

    static func surface(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#1E2A2A") : Color.white
    }

    static func surfaceElevated(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#243333") : Color(hex: "#F8F6F0")
    }

    static func primaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? cream : deepGreen
    }

    static func secondaryText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color(hex: "#9ABFBA") : Color(hex: "#557571")
    }

    static func invertedBg(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? cream : deepGreen
    }

    static func invertedText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? deepGreen : cream
    }

    static func cardBorder(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.06)
    }

    static func glassBackground(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(hex: "#1E2A2A").opacity(0.7)
            : Color.white.opacity(0.65)
    }

    // MARK: Spacing
    static let spacingXS: CGFloat  = 4
    static let spacingSM: CGFloat  = 8
    static let spacingMD: CGFloat  = 16
    static let spacingLG: CGFloat  = 24
    static let spacingXL: CGFloat  = 32
    static let spacingXXL: CGFloat = 48

    // MARK: Corner Radius
    static let radiusSM: CGFloat  = 8
    static let radiusMD: CGFloat  = 16
    static let radiusLG: CGFloat  = 24
    static let radiusXL: CGFloat  = 32
    static let radiusFull: CGFloat = 100

    // MARK: Shadows
    static func cardShadow(_ scheme: ColorScheme) -> some View {
        Group {
            if scheme == .dark {
                AnyView(Color.clear)
            } else {
                AnyView(Color.clear)
            }
        }
    }
}

// MARK: - Color Hex Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red:   Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Reusable Modifiers

struct VoltisCard: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var padding: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                    .fill(VoltisTheme.surface(colorScheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: VoltisTheme.radiusLG)
                            .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                    )
                    .shadow(
                        color: colorScheme == .dark
                            ? Color.black.opacity(0.3)
                            : Color.black.opacity(0.06),
                        radius: 16, x: 0, y: 4
                    )
            )
    }
}

struct GlassCard: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                    )
            )
    }
}

extension View {
    func voltisCard(padding: CGFloat = 20) -> some View {
        self.modifier(VoltisCard(padding: padding))
    }

    func glassCard(cornerRadius: CGFloat = 24, padding: CGFloat = 20) -> some View {
        self.modifier(GlassCard(cornerRadius: cornerRadius, padding: padding))
    }
}

// MARK: - Voltis Primary Button
struct VoltisButton: View {
    let title: String
    let action: () -> Void
    var isLoading: Bool = false
    var style: ButtonStyle = .primary

    @Environment(\.colorScheme) var colorScheme

    enum ButtonStyle { case primary, secondary, ghost }

    var bgColor: Color {
        switch style {
        case .primary:   return VoltisTheme.invertedBg(colorScheme)
        case .secondary: return VoltisTheme.accentGreen.opacity(0.15)
        case .ghost:     return Color.clear
        }
    }

    var fgColor: Color {
        switch style {
        case .primary:   return VoltisTheme.invertedText(colorScheme)
        case .secondary: return VoltisTheme.accentGreen
        case .ghost:     return VoltisTheme.secondaryText(colorScheme)
        }
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(fgColor)
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundColor(fgColor)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(bgColor)
            .cornerRadius(VoltisTheme.radiusMD)
            .overlay(
                style == .ghost
                ? RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                    .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                : nil
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}

// MARK: - Voltis Text Field
struct VoltisTextField: View {
    let placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    var icon: String? = nil
    var keyboardType: UIKeyboardType = .default

    @Environment(\.colorScheme) var colorScheme
    @State private var showPassword = false

    var body: some View {
        HStack(spacing: 12) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                    .frame(width: 20)
            }

            if isSecure && !showPassword {
                SecureField(placeholder, text: $text)
                    .font(.system(size: 15))
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 15))
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            if isSecure {
                Button {
                    showPassword.toggle()
                } label: {
                    Image(systemName: showPassword ? "eye.slash" : "eye")
                        .font(.system(size: 14))
                        .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(VoltisTheme.surfaceElevated(colorScheme))
        .cornerRadius(VoltisTheme.radiusMD)
        .overlay(
            RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
        )
    }
}

// MARK: - Stat Mini Card
struct StatMiniCard: View {
    let title: String
    let value: String
    let subtitle: String
    var icon: String = "chart.bar.fill"
    var accent: Color = VoltisTheme.accentGreen

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(accent)
                Spacer()
            }
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(VoltisTheme.primaryText(colorScheme))

            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(VoltisTheme.secondaryText(colorScheme))
                .lineLimit(1)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                .fill(VoltisTheme.surface(colorScheme))
                .overlay(
                    RoundedRectangle(cornerRadius: VoltisTheme.radiusMD)
                        .stroke(VoltisTheme.cardBorder(colorScheme), lineWidth: 1)
                )
                .shadow(
                    color: Color.black.opacity(0.05),
                    radius: 8, x: 0, y: 2
                )
        )
    }
}
