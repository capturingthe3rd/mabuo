import SwiftUI

struct QuestRow: View {
    let quest: DailyQuest
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(quest.isCompleted ? .green : RebuildTheme.statColor(quest.stat))

                VStack(alignment: .leading, spacing: 4) {
                    Text(quest.title)
                        .font(.headline)
                        .foregroundStyle(RebuildTheme.ink)
                    Text(quest.detail)
                        .font(.subheadline)
                        .foregroundStyle(RebuildTheme.muted)
                }

                Spacer(minLength: 8)

                Label("\(quest.xpReward)", systemImage: quest.stat.symbolName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(RebuildTheme.statColor(quest.stat))
                    .labelStyle(.titleAndIcon)
            }
            .padding(12)
            .background(RebuildTheme.card, in: RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(.black.opacity(0.07), lineWidth: 1)
        }
        }
        .buttonStyle(.plain)
        .disabled(quest.isCompleted)
    }
}

#Preview {
    QuestRow(quest: SampleData.makeQuests()[0], onToggle: {})
        .padding()
}
