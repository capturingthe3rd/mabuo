import SwiftUI

struct PACOrbView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: PACPresenceState
    var size: CGFloat = 34

    var body: some View {
        TimelineView(.animation) { timeline in
            let pulse = reduceMotion ? 0.5 : pulseValue(at: timeline.date)

            ZStack {
                Circle()
                    .fill(.black.opacity(0.24))

                Circle()
                    .fill(orbGradient)
                    .blur(radius: size * 0.05)
                    .scaleEffect(0.72 + pulse * 0.08)

                Circle()
                    .stroke(AuroraTheme.alabaster.opacity(0.26), lineWidth: 1)

                Image(systemName: state.symbolName)
                    .font(.system(size: max(11, size * 0.34), weight: .bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .symbolEffect(.pulse, value: state)
            }
            .frame(width: size, height: size)
            .shadow(color: accent.opacity(0.26 + pulse * 0.18), radius: 10 + pulse * 8)
            .accessibilityLabel("PAC \(state.title)")
        }
    }

    private var accent: Color {
        switch state {
        case .online: AuroraTheme.cyan
        case .listening: AuroraTheme.mint
        case .thinking: AuroraTheme.violet
        case .speaking: AuroraTheme.cyan
        case .timing: AuroraTheme.gold
        case .logging: AuroraTheme.mint
        case .reviewing: AuroraTheme.violet
        case .muted: AuroraTheme.tertiaryText
        }
    }

    private var orbGradient: some ShapeStyle {
        RadialGradient(
            colors: [
                AuroraTheme.primaryText.opacity(state == .muted ? 0.10 : 0.72),
                accent.opacity(state == .muted ? 0.22 : 0.84),
                AuroraTheme.electricBlue.opacity(state == .muted ? 0.08 : 0.38)
            ],
            center: .topLeading,
            startRadius: 1,
            endRadius: size
        )
    }

    private func pulseValue(at date: Date) -> CGFloat {
        let speed = state == .muted ? 0.8 : 1.35
        return (sin(date.timeIntervalSinceReferenceDate * speed) + 1) / 2
    }
}

struct PACStatusRow: View {
    let cue: PACCommandCue
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 10) {
            PACOrbView(state: cue.state, size: compact ? 30 : 38)

            VStack(alignment: .leading, spacing: 2) {
                Text(cue.headline)
                    .font((compact ? Font.caption : Font.subheadline).weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.78)

                Text(cue.detail)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(compact ? 1 : 2)
                    .minimumScaleFactor(0.76)
            }

            Spacer(minLength: 0)
        }
        .padding(compact ? 10 : 12)
        .background(AuroraTheme.alabaster.opacity(0.065), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
    }
}

struct PACAudioStatusPill: View {
    let status: PACAudioRouteStatus

    var body: some View {
        Label(status.headline, systemImage: status.isLikelyAirPods ? "airpodspro" : "waveform")
            .font(.caption2.weight(.black))
            .foregroundStyle(status.isLikelyAirPods ? AuroraTheme.cyan : AuroraTheme.secondaryText)
            .lineLimit(1)
            .minimumScaleFactor(0.72)
            .padding(.horizontal, 10)
            .frame(height: 28)
            .background(AuroraTheme.alabaster.opacity(0.055), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
            .accessibilityLabel(status.headline)
    }
}

#Preview {
    VStack(spacing: 12) {
        PACStatusRow(cue: .today(readinessScore: 82, nextWorkoutTitle: "Upper Rebuild", mealCount: 1, rank: "D"))
        PACStatusRow(cue: .workout(completedSets: 3, targetSets: 12, timerPhase: "Rest", didJustLogSet: true), compact: true)
    }
    .padding()
    .background(AuroraPageBackground())
}
