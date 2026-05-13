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
        .background(AuroraTheme.alabaster.opacity(0.055), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.09), lineWidth: 1)
        }
    }
}

#Preview {
    StatProgressRow(stat: .strength, xp: 120)
        .padding()
}
