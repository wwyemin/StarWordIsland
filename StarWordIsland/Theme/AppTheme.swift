import SwiftUI

enum AppTheme {
    static let creamTop = Color(hex: "FFF8F3")
    static let creamBottom = Color(hex: "FFF1F7")
    static let cardBg = Color.white
    static let berryPink = Color(hex: "FF6B8B")
    static let berryDark = Color(hex: "E0486B")
    static let sunnyGold = Color(hex: "FFB830")
    static let sunnyDark = Color(hex: "E0960E")
    static let mintGreen = Color(hex: "34C789")
    static let mintDark = Color(hex: "1DA36B")
    static let skyBlue = Color(hex: "4DA6FF")
    static let skyDark = Color(hex: "2782E0")
    static let lavender = Color(hex: "8B7BFF")
    static let lavenderDark = Color(hex: "6654E6")
    static let softText = Color(hex: "2D2640")
    static let mutedText = Color(hex: "7B738E")
    static let softBorder = Color(hex: "F1E7EF")
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = (int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}

struct StorybookBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.creamTop, Color(hex: "FFF4FA"), Color(hex: "F4F9FF")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(hex: "FFE1EC").opacity(0.45))
                .frame(width: 260, height: 260)
                .blur(radius: 20)
                .offset(x: -130, y: -320)

            Circle()
                .fill(Color(hex: "DFF1FF").opacity(0.5))
                .frame(width: 280, height: 280)
                .blur(radius: 24)
                .offset(x: 150, y: -120)

            Circle()
                .fill(Color(hex: "FFF2C9").opacity(0.42))
                .frame(width: 240, height: 240)
                .blur(radius: 24)
                .offset(x: -110, y: 280)
        }
        .allowsHitTesting(false)
    }
}

struct Bouncy3DButtonStyle: ButtonStyle {
    let topColor: Color
    let bottomColor: Color
    var cornerRadius: CGFloat = 20

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(bottomColor)
                        .offset(y: configuration.isPressed ? 1 : 5)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(topColor)
                }
            )
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.spring(response: 0.22, dampingFraction: 0.68), value: configuration.isPressed)
    }
}

struct SoftCardStyle: ViewModifier {
    var cornerRadius: CGFloat = 22
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppTheme.cardBg)
                    .shadow(color: Color(hex: "8E6C88").opacity(0.09), radius: 14, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AppTheme.softBorder, lineWidth: 1)
            )
    }
}

extension View {
    func softCard(cornerRadius: CGFloat = 22, padding: CGFloat = 16) -> some View {
        modifier(SoftCardStyle(cornerRadius: cornerRadius, padding: padding))
    }
}

struct WordTagPill: View {
    let text: String
    let bgColor: Color
    let fgColor: Color

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(fgColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(bgColor))
    }
}
