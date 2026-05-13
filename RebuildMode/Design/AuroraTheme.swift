import SwiftUI

enum AuroraTheme {
    static let onyx = Color(red: 0.039, green: 0.039, blue: 0.039)
    static let obsidian = Color(red: 0.075, green: 0.078, blue: 0.082)
    static let graphite = Color(red: 0.16, green: 0.17, blue: 0.18)
    static let blueSlate = Color(red: 0.325, green: 0.408, blue: 0.471)
    static let chrome = Color(red: 0.76, green: 0.78, blue: 0.78)
    static let alabaster = Color(red: 0.898, green: 0.894, blue: 0.886)

    static let backgroundBase = onyx
    static let backgroundLift = Color(red: 0.11, green: 0.12, blue: 0.13)
    static let primaryText = Color.white
    static let secondaryText = alabaster.opacity(0.72)
    static let tertiaryText = alabaster.opacity(0.50)

    static let violet = Color(red: 0.58, green: 0.66, blue: 0.996)
    static let cyan = Color(red: 0.0, green: 1.0, blue: 1.0)
    static let magenta = Color(red: 1.0, green: 0.27, blue: 0.0)
    static let gold = Color(red: 1.0, green: 0.843, blue: 0.0)
    static let mint = Color(red: 0.85, green: 0.97, blue: 0.33)
    static let burgundy = Color(red: 0.50, green: 0.0, blue: 0.125)
    static let electricBlue = Color(red: 0.0, green: 0.0, blue: 1.0)

    static let motionQuick = Animation.smooth(duration: 0.20, extraBounce: 0.0)
    static let motionStandard = Animation.smooth(duration: 0.26, extraBounce: 0.0)
    static let motionSettle = Animation.smooth(duration: 0.32, extraBounce: 0.01)

    static let trainingAccent = magenta
    static let engineAccent = cyan
    static let fuelAccent = gold
    static let recoveryAccent = violet
    static let disciplineAccent = mint
    static let craftAccent = Color(red: 0.48, green: 0.72, blue: 1.0)

    static var dashboardBackground: some ShapeStyle {
        LinearGradient(
            colors: [backgroundBase, backgroundLift, obsidian, backgroundBase],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var auroraWash: some ShapeStyle {
        RadialGradient(
            colors: [blueSlate.opacity(0.34), chrome.opacity(0.09), .clear],
            center: .topLeading,
            startRadius: 20,
            endRadius: 520
        )
    }

    static func accent(for stat: AthleteStat) -> Color {
        switch stat {
        case .strength: trainingAccent
        case .engine: engineAccent
        case .fuel: fuelAccent
        case .recovery: recoveryAccent
        case .discipline: disciplineAccent
        case .craft: craftAccent
        }
    }
}

struct AuroraGlassCard: ViewModifier {
    var cornerRadius: CGFloat = 22
    var opacity: Double = 0.12

    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(AuroraTheme.alabaster.opacity(opacity), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(AuroraTheme.alabaster.opacity(0.14), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.16), radius: 12, y: 6)
    }
}

extension View {
    func auroraGlassCard(cornerRadius: CGFloat = 22, opacity: Double = 0.12) -> some View {
        modifier(AuroraGlassCard(cornerRadius: cornerRadius, opacity: opacity))
    }
}

struct AuroraPageBackground: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(AuroraTheme.dashboardBackground)
            Rectangle()
                .fill(AuroraTheme.auroraWash)
            RadialGradient(
                colors: [AuroraTheme.cyan.opacity(0.14), AuroraTheme.gold.opacity(0.05), .clear],
                center: .bottomTrailing,
                startRadius: 30,
                endRadius: 520
            )
        }
        .ignoresSafeArea()
    }
}

struct AuroraPageHeader: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    var symbolName: String = "sparkles"

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(eyebrow, systemImage: symbolName)
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.secondaryText)

                Spacer()

                Text("Mabuo")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .padding(.horizontal, 10)
                    .frame(height: 28)
                    .background(.white.opacity(0.08), in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(.white.opacity(0.12), lineWidth: 1)
                    }
            }

            Text(title)
                .font(.title.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.82)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AuroraIconBadge: View {
    let symbolName: String
    var accent: Color = AuroraTheme.violet

    var body: some View {
        Image(systemName: symbolName)
            .font(.headline.weight(.bold))
            .foregroundStyle(AuroraTheme.primaryText)
            .frame(width: 40, height: 40)
            .background(accent.opacity(0.28), in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            }
    }
}
