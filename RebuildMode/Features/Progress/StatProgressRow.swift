import SwiftUI

struct StatProgressRow: View {
    let stat: AthleteStat
    let xp: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(stat.rawValue, systemImage: stat.symbolName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Spacer()
                Text("\(xp) XP")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            SwiftUI.ProgressView(value: Double(xp % 500), total: 500)
                .tint(AuroraTheme.accent(for: stat))
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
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
