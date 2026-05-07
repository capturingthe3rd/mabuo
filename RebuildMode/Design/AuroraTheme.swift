import SwiftUI

enum AuroraTheme {
    static let backgroundBase = Color(red: 0.03, green: 0.03, blue: 0.07)
    static let backgroundLift = Color(red: 0.09, green: 0.07, blue: 0.16)
    static let primaryText = Color.white
    static let secondaryText = Color.white.opacity(0.70)
    static let tertiaryText = Color.white.opacity(0.52)

    static let violet = Color(red: 0.57, green: 0.42, blue: 1.0)
    static let cyan = Color(red: 0.25, green: 0.86, blue: 1.0)
    static let magenta = Color(red: 1.0, green: 0.36, blue: 0.68)
    static let gold = Color(red: 1.0, green: 0.78, blue: 0.32)
    static let mint = Color(red: 0.34, green: 0.93, blue: 0.66)

    static let trainingAccent = magenta
    static let engineAccent = cyan
    static let fuelAccent = gold
    static let recoveryAccent = violet
    static let disciplineAccent = mint
    static let craftAccent = Color(red: 0.48, green: 0.72, blue: 1.0)

    static var dashboardBackground: some ShapeStyle {
        LinearGradient(
            colors: [backgroundBase, backgroundLift, backgroundBase],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var auroraWash: some ShapeStyle {
        RadialGradient(
            colors: [violet.opacity(0.46), cyan.opacity(0.16), .clear],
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
            .background(.white.opacity(opacity), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.white.opacity(0.16), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.26), radius: 28, y: 16)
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
                colors: [AuroraTheme.magenta.opacity(0.22), .clear],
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
                .font(.largeTitle.weight(.black))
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
