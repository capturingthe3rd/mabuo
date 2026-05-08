import SwiftUI

struct RebuildWeekMapView: View {
    enum PresentationStyle {
        case card
        case embedded
    }

    let tiles: [TrainingDayTile]
    var presentationStyle: PresentationStyle = .card

    var body: some View {
        content
            .applyWeekMapPresentation(presentationStyle)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Rebuild Week Map", systemImage: "square.grid.3x3")
                .font(.headline)
                .foregroundStyle(AuroraTheme.primaryText)

            HStack(alignment: .top, spacing: 8) {
                ForEach(tiles) { tile in
                    TrainingDayTileView(tile: tile)
                }
            }

            Text("Completed sessions glow stronger. Recovery days stay calm. Fuel dots appear when meals are logged.")
                .font(.caption)
                .foregroundStyle(AuroraTheme.tertiaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private extension View {
    @ViewBuilder
    func applyWeekMapPresentation(_ style: RebuildWeekMapView.PresentationStyle) -> some View {
        switch style {
        case .card:
            self.auroraGlassCard(cornerRadius: 24, opacity: 0.11)
        case .embedded:
            self
        }
    }
}

private struct TrainingDayTileView: View {
    let tile: TrainingDayTile

    var body: some View {
        VStack(spacing: 7) {
            Text(tile.label)
                .font(.caption2.weight(.black))
                .foregroundStyle(tile.isToday ? AuroraTheme.primaryText : AuroraTheme.tertiaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(fillColor)
                .frame(height: tile.isToday ? 54 : 46)
                .overlay {
                    VStack(spacing: 4) {
                        Image(systemName: symbolName)
                            .font(.caption.weight(.bold))
                        if tile.fuelSignal != nil {
                            Circle()
                                .fill(AuroraTheme.gold)
                                .frame(width: 5, height: 5)
                        }
                    }
                    .foregroundStyle(AuroraTheme.primaryText)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(tile.isToday ? AuroraTheme.cyan.opacity(0.8) : .white.opacity(0.14), lineWidth: tile.isToday ? 2 : 1)
                }

            Text(shortTitle)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.68)
                .frame(height: 28, alignment: .top)
        }
        .frame(maxWidth: .infinity)
    }

    private var shortTitle: String {
        if tile.title.localizedCaseInsensitiveContains("Reset") {
            return "Reset"
        }
        if tile.title.localizedCaseInsensitiveContains("Day 1") {
            return "Base 1"
        }
        if tile.title.localizedCaseInsensitiveContains("Day 2") {
            return "Base 2"
        }
        return tile.state.rawValue.capitalized
    }

    private var fillColor: Color {
        switch tile.state {
        case .completed:
            return AuroraTheme.mint.opacity(0.76)
        case .today:
            return AuroraTheme.cyan.opacity(0.46)
        case .upcoming:
            return AuroraTheme.violet.opacity(0.18)
        case .recovery:
            return AuroraTheme.recoveryAccent.opacity(0.20)
        case .missed:
            return AuroraTheme.tertiaryText.opacity(0.16)
        }
    }

    private var symbolName: String {
        switch tile.state {
        case .completed:
            return "checkmark"
        case .today:
            return "scope"
        case .upcoming:
            return "arrow.forward"
        case .recovery:
            return "lungs.fill"
        case .missed:
            return "minus"
        }
    }
}

#Preview {
    RebuildWeekMapView(
        tiles: CoachService().weekMap(
            program: SampleData.makeTrainingProgram(),
            date: .now,
            workouts: [],
            meals: []
        )
    )
    .padding()
    .background(AuroraPageBackground())
}
