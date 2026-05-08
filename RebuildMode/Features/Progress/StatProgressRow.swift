import SwiftUI

struct StatProgressRow: View {
    let stat: AthleteStat
    let xp: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Label(stat.rawValue, systemImage: stat.symbolName)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer()
                Text("\(xp) XP")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            SwiftUI.ProgressView(value: Double(xp % 500), total: 500)
                .tint(AuroraTheme.accent(for: stat))
        }
        .padding(13)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.10), lineWidth: 1)
        }
    }
}

#Preview {
    StatProgressRow(stat: .strength, xp: 120)
        .padding()
}
