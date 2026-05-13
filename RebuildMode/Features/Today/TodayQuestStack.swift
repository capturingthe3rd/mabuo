import SwiftUI

struct TodayQuestStack: View {
    let quests: [DailyQuest]
    let onToggle: (DailyQuest) -> Void
    @State private var ripplingQuestID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(quests) { quest in
                Button {
                    triggerRippleIfNeeded(for: quest)
                    onToggle(quest)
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
                    .overlay {
                        ProofRippleView(
                            accent: AuroraTheme.accent(for: quest.stat),
                            isVisible: ripplingQuestID == quest.id
                        )
                    }
                }
                .buttonStyle(.plain)
                .accessibilityHint(quest.isCompleted ? "Tap to uncheck this proof." : "Tap to complete this proof.")
            }
        }
        .auroraGlassCard(cornerRadius: 24, opacity: 0.10)
    }

    private func triggerRippleIfNeeded(for quest: DailyQuest) {
        guard quest.isCompleted == false else { return }

        withAnimation(.smooth(duration: 0.22, extraBounce: 0)) {
            ripplingQuestID = quest.id
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(520))
            guard ripplingQuestID == quest.id else { return }
            withAnimation(.easeOut(duration: 0.24)) {
                ripplingQuestID = nil
            }
        }
    }
}

private struct ProofRippleView: View {
    let accent: Color
    let isVisible: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(accent.opacity(isVisible ? 0.28 : 0), lineWidth: isVisible ? 1.4 : 0.8)
            .scaleEffect(isVisible ? 1.018 : 0.985)
            .opacity(isVisible ? 1 : 0)
            .allowsHitTesting(false)
    }
}
