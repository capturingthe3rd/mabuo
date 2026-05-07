import SwiftUI

struct TodayQuestStack: View {
    let quests: [DailyQuest]
    let onComplete: (DailyQuest) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(quests) { quest in
                Button {
                    onComplete(quest)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.title3.weight(.bold))
                            .foregroundStyle(quest.isCompleted ? AuroraTheme.mint : AuroraTheme.accent(for: quest.stat))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(quest.title)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AuroraTheme.primaryText)
                            Text(quest.detail)
                                .font(.caption)
                                .foregroundStyle(AuroraTheme.secondaryText)
                        }

                        Spacer(minLength: 8)

                        Text("+\(quest.xpReward)")
                            .font(.caption.weight(.black))
                            .foregroundStyle(AuroraTheme.accent(for: quest.stat))
                    }
                    .padding(12)
                    .background(.white.opacity(quest.isCompleted ? 0.06 : 0.10), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(.white.opacity(0.10), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
                .disabled(quest.isCompleted)
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }
}
