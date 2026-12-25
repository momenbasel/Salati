import SwiftUI

enum QiblatiTheme {
    static let abyssGreen = Color(red: 0.02, green: 0.10, blue: 0.08)
    static let secondaryGreen = Color(red: 0.04, green: 0.20, blue: 0.16)
    static let surfaceGreen = Color(red: 0.06, green: 0.27, blue: 0.20)
    static let surfaceLight = Color(red: 0.13, green: 0.36, blue: 0.28)
    static let qiblaGreen = Color(red: 0.49, green: 0.95, blue: 0.68)
    static let ivory = Color(red: 1, green: 0.98, blue: 0.92)
    static let gold = Color(red: 0.93, green: 0.76, blue: 0.45)
    static let brightGold = Color(red: 1, green: 0.85, blue: 0.52)
    static let darkGold = Color(red: 0.71, green: 0.52, blue: 0.25)
    static let paleGold = Color(red: 1, green: 0.91, blue: 0.72)
    static let hairline = gold.opacity(0.28)
    static let backgroundGradient = LinearGradient(
        colors: [secondaryGreen, abyssGreen], startPoint: .top, endPoint: .bottom)
    static let surfaceGradient = LinearGradient(
        colors: [surfaceGreen, secondaryGreen], startPoint: .topLeading, endPoint: .bottomTrailing)
    static let goldGradient = LinearGradient(
        colors: [gold, paleGold, gold], startPoint: .leading, endPoint: .trailing)
    static let goldVerticalGradient = LinearGradient(
        colors: [brightGold, darkGold], startPoint: .top, endPoint: .bottom)
    static let goldAngularGradient = AngularGradient(
        colors: [gold, paleGold, darkGold, brightGold, gold], center: .center)

    static func titleFont(size: CGFloat) -> Font { .system(size: size, weight: .semibold, design: .serif) }
    static func arabicFont(size: CGFloat) -> Font { .system(size: size) }
    static func arabicBoldFont(size: CGFloat) -> Font { .system(size: size, weight: .semibold) }
}

struct IslamicPatternBackground: View {
    let opacity: Double

    var body: some View {
        Canvas { context, size in
            let tile = Path(CGRect(x: -17, y: -17, width: 34, height: 34))
            for x in stride(from: 0.0, through: size.width + 48, by: 48) {
                for y in stride(from: 0.0, through: size.height + 48, by: 48) {
                    var motif = context
                    motif.translateBy(x: x, y: y)
                    motif.stroke(tile, with: .color(QiblatiTheme.paleGold), lineWidth: 0.8)
                    motif.rotate(by: .degrees(45))
                    motif.stroke(tile, with: .color(QiblatiTheme.paleGold), lineWidth: 0.8)
                }
            }
        }
        .opacity(opacity)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

struct OrnamentalDivider: View {
    let width: CGFloat
    var starSize: CGFloat = 7

    var body: some View {
        HStack(spacing: 8) {
            Rectangle().frame(height: 1)
            Image(systemName: "diamond.fill").font(.system(size: starSize))
            Rectangle().frame(height: 1)
        }
        .frame(width: width)
        .foregroundStyle(QiblatiTheme.gold.opacity(0.6))
        .accessibilityHidden(true)
    }
}

extension View {
    func qiblatiCard(cornerRadius: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(QiblatiTheme.surfaceGradient, in: shape)
            .overlay(shape.strokeBorder(QiblatiTheme.hairline, lineWidth: 1))
    }

    func goldShimmer() -> some View {
        overlay {
            LinearGradient(colors: [.clear, QiblatiTheme.ivory.opacity(0.4), .clear],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .mask(self)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}
