import SwiftUI

struct StatPill: View {
    let stat: AthleteStat
    let xp: Int

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: stat.symbolName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(RebuildTheme.statColor(stat))

            VStack(alignment: .leading, spacing: 2) {
                Text(stat.rawValue)
                    .font(.caption)
                    .foregroundStyle(RebuildTheme.muted)
                Text("\(xp) XP")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(RebuildTheme.ink)
                    .contentTransition(.numericText())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(RebuildTheme.cardSecondary, in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    StatPill(stat: .strength, xp: 120)
        .padding()
}
