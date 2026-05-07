import SwiftUI

enum RebuildTheme {
    static let background = Color(red: 0.97, green: 0.98, blue: 0.98)
    static let card = Color.white
    static let cardSecondary = Color(red: 0.93, green: 0.96, blue: 0.97)
    static let ink = Color(red: 0.07, green: 0.09, blue: 0.12)
    static let muted = Color(red: 0.42, green: 0.47, blue: 0.52)
    static let teal = Color(red: 0.15, green: 0.70, blue: 0.76)
    static let gold = Color(red: 0.94, green: 0.72, blue: 0.27)
    static let ember = Color(red: 0.89, green: 0.32, blue: 0.28)
    static let violet = Color(red: 0.58, green: 0.42, blue: 0.94)

    static func statColor(_ stat: AthleteStat) -> Color {
        switch stat {
        case .strength: ember
        case .engine: teal
        case .fuel: gold
        case .recovery: violet
        case .discipline: .green
        case .craft: .cyan
        }
    }
}

struct RebuildCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(RebuildTheme.card, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(.black.opacity(0.08), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.05), radius: 14, y: 6)
    }
}

extension View {
    func rebuildCard() -> some View {
        modifier(RebuildCard())
    }
}
