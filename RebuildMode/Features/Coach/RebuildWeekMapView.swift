import SwiftUI

struct RebuildWeekMapView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    enum PresentationStyle {
        case card
        case embedded
    }

    private enum DetailBubble: String {
        case phase
        case protocolBubble

        var isPhase: Bool {
            self == .phase
        }
    }

    let tiles: [TrainingDayTile]
    var presentationStyle: PresentationStyle = .card
    var focusCue: String? = nil
    var focusStats: [RebuildWeekMapFocusStat] = []
    var phaseTitle: String = "Phase"
    var phaseSubtitle: String = "Week purpose, progression target, and guardrail."
    var phaseDetail: String = "Build the base: clean reps, honest logging, and one rep in reserve."
    var protocolTitle: String = "Protocol"
    var protocolSubtitle: String = "Why today exists."
    var protocolDetail: String = "Mabuo is matching today's work to your current rebuild signal."
    var onExpandedChanged: (Bool) -> Void = { _ in }
    var onDetailBubbleChanged: (String?) -> Void = { _ in }
    @State private var isExpanded = false
    @State private var activeBubble: DetailBubble?

    var body: some View {
        content
            .applyWeekMapPresentation(presentationStyle)
            .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: isExpanded)
            .animation(reduceMotion ? nil : AuroraTheme.motionQuick, value: activeBubble)
    }

    private var content: some View {
        ZStack {
            VStack(alignment: .leading, spacing: 12) {
                Button {
                    toggleCalendar()
                } label: {
                    HStack(spacing: 10) {
                    Image(systemName: "calendar")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.trainingAccent)
                        .frame(width: 30, height: 30)
                        .background(AuroraTheme.alabaster.opacity(0.08), in: Circle())

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Rebuild Week Map")
                            .font(.subheadline.weight(.black))
                            .foregroundStyle(AuroraTheme.primaryText)
                        Text(focusCue ?? todaySubtitle)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AuroraTheme.secondaryText)
                            .lineLimit(focusCue == nil ? 1 : 2)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer(minLength: 0)

                    Image(systemName: isExpanded ? "xmark" : "calendar.badge.plus")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                    }
                }
                .buttonStyle(.plain)

                Button {
                    toggleCalendar()
                } label: {
                    HStack(spacing: 6) {
                        ForEach(tiles.prefix(7)) { tile in
                            CompactTrainingDayDot(tile: tile)
                        }
                    }
                }
                .buttonStyle(.plain)

                HStack(spacing: 8) {
                    weekMapBubbleButton(
                        title: phaseTitle,
                        subtitle: "Week detail",
                        symbolName: "map",
                        accent: AuroraTheme.cyan,
                        bubble: .phase
                    )

                    weekMapBubbleButton(
                        title: protocolTitle,
                        subtitle: "Why today",
                        symbolName: "bolt.heart",
                        accent: AuroraTheme.gold,
                        bubble: .protocolBubble
                    )
                }

                if let activeBubble {
                    RebuildWeekMapDetailBubble(
                        title: activeBubble.isPhase ? phaseTitle : protocolTitle,
                        subtitle: activeBubble.isPhase ? phaseSubtitle : protocolSubtitle,
                        detail: activeBubble.isPhase ? phaseDetail : protocolDetail,
                        symbolName: activeBubble.isPhase ? "map" : "bolt.heart",
                        accent: activeBubble.isPhase ? AuroraTheme.cyan : AuroraTheme.gold
                    )
                    .id("week-map-\(activeBubble.rawValue)")
                }
            }

            if isExpanded {
                RebuildWeekCalendarBubble(
                    tiles: tiles,
                    focusStats: focusStats,
                    onClose: {
                        withAnimation(AuroraTheme.motionQuick) {
                            isExpanded = false
                            onExpandedChanged(false)
                        }
                    }
                )
                .padding(.horizontal, 2)
                .zIndex(5)
            }
        }
        .padding(12)
        .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
    }

    private var todaySubtitle: String {
        guard let today = tiles.first(where: \.isToday) else {
            return "Tap for calendar view"
        }
        return "Today: \(today.title)"
    }

    private func toggleCalendar() {
        isExpanded.toggle()
        if isExpanded {
            activeBubble = nil
            onDetailBubbleChanged(nil)
        }
        onExpandedChanged(isExpanded)
    }

    private func toggleBubble(_ bubble: DetailBubble) {
        activeBubble = activeBubble == bubble ? nil : bubble
        if activeBubble != nil {
            isExpanded = false
            onExpandedChanged(false)
        }
        onDetailBubbleChanged(activeBubble?.rawValue)
    }

    private func weekMapBubbleButton(
        title: String,
        subtitle: String,
        symbolName: String,
        accent: Color,
        bubble: DetailBubble
    ) -> some View {
        Button {
            toggleBubble(bubble)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: symbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(accent)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                    Text(subtitle)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AuroraTheme.tertiaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 42, alignment: .leading)
            .padding(.horizontal, 10)
            .background(activeBubble == bubble ? accent.opacity(0.17) : AuroraTheme.alabaster.opacity(0.07), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(activeBubble == bubble ? accent.opacity(0.36) : AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct RebuildWeekCalendarBubble: View {
    let tiles: [TrainingDayTile]
    let focusStats: [RebuildWeekMapFocusStat]
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "calendar")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.trainingAccent)
                    .frame(width: 30, height: 30)
                    .background(AuroraTheme.trainingAccent.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text("Rebuild Calendar")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("Move week by week and tap a day for its training signal.")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                }

                Spacer(minLength: 0)

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .frame(width: 32, height: 32)
                        .background(AuroraTheme.alabaster.opacity(0.10), in: Circle())
                }
                .buttonStyle(.plain)
            }

            WeekCalendarDetailView(tiles: tiles, presentationStyle: .inline)

            WeekWorkSummaryStrip(tiles: tiles, focusStats: focusStats)
        }
        .padding(14)
        .background(AuroraTheme.obsidian.opacity(0.97), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(AuroraTheme.trainingAccent.opacity(0.28), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.24), radius: 18, y: 10)
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.975, anchor: .center)),
            removal: .opacity.combined(with: .scale(scale: 0.985, anchor: .center))
        ))
    }
}

private struct WeekWorkSummaryStrip: View {
    let tiles: [TrainingDayTile]
    let focusStats: [RebuildWeekMapFocusStat]

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text("Week Work")
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.cyan)

                Spacer(minLength: 0)

                Text("\(completedCount)/\(trainingCount) days done")
                    .font(.caption2.monospacedDigit().weight(.black))
                    .foregroundStyle(AuroraTheme.secondaryText)
            }

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    MabuoCompactStatChip(title: "Done", value: "\(completedCount)", accent: AuroraTheme.mint)
                    MabuoCompactStatChip(title: "Open", value: "\(openCount)", accent: AuroraTheme.cyan)
                }

                if !focusStats.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(focusStats) { stat in
                            MabuoCompactStatChip(title: stat.title, value: stat.value, accent: stat.accent)
                        }
                    }
                }
            }
        }
        .padding(11)
        .background(AuroraTheme.alabaster.opacity(0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
        }
    }

    private var completedCount: Int {
        tiles.filter { $0.state == .completed }.count
    }

    private var trainingCount: Int {
        tiles.filter { $0.state != .recovery }.count
    }

    private var openCount: Int {
        max(0, trainingCount - completedCount)
    }
}

struct RebuildWeekMapFocusStat: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    var accent: Color = AuroraTheme.cyan
}

private struct RebuildWeekMapDetailBubble: View {
    let title: String
    let subtitle: String
    let detail: String
    let symbolName: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: symbolName)
                .font(.subheadline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            Text(subtitle)
                .font(.caption.weight(.black))
                .foregroundStyle(accent)

            Text(detail)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accent.opacity(0.11), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .stroke(accent.opacity(0.24), lineWidth: 1)
        }
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.96, anchor: .top)).combined(with: .move(edge: .top)),
            removal: .opacity.combined(with: .scale(scale: 0.98, anchor: .top))
        ))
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

private struct CompactTrainingDayDot: View {
    let tile: TrainingDayTile

    var body: some View {
        VStack(spacing: 5) {
            Text(tile.label)
                .font(.caption2.weight(.black))
                .foregroundStyle(tile.isToday ? AuroraTheme.primaryText : AuroraTheme.tertiaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(fillColor)
                .frame(height: tile.isToday ? 24 : 20)
                .overlay {
                    Image(systemName: symbolName)
                        .font(.caption2.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(tile.isToday ? AuroraTheme.cyan.opacity(0.8) : .white.opacity(0.14), lineWidth: tile.isToday ? 2 : 1)
                }
        }
        .frame(maxWidth: .infinity)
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

private struct WeekCalendarDetailView: View {
    enum PresentationStyle {
        case full
        case inline
    }

    let tiles: [TrainingDayTile]
    var presentationStyle: PresentationStyle = .full
    @State private var selectedTileID: String?
    @State private var weekAnchorDate: Date?
    private let calendar = Calendar.current

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                weekArrowButton(systemName: "chevron.left") {
                    moveWeek(by: -1)
                }

                Text(monthTitle)
                    .font(presentationStyle == .inline ? .caption.weight(.black) : .title3.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(maxWidth: .infinity)

                weekArrowButton(systemName: "chevron.right") {
                    moveWeek(by: 1)
                }
            }

            HStack(spacing: 6) {
                ForEach(weekDays, id: \.self) { date in
                    MiniWeekDayButton(
                        date: date,
                        tile: tile(for: date),
                        isSelected: isSelected(date)
                    ) {
                        select(date)
                    }
                }
            }

            if let selectedTile {
                MiniWeekSelectedBubble(tile: selectedTile, accent: stateColor(for: selectedTile))
                    .transition(.opacity.combined(with: .scale(scale: 0.97, anchor: .top)).combined(with: .move(edge: .top)))
            } else {
                MiniWeekOpenBubble(date: selectedDate)
                    .transition(.opacity.combined(with: .scale(scale: 0.97, anchor: .top)))
            }
        }
        .padding(presentationStyle == .inline ? 0 : 16)
        .onAppear {
            if weekAnchorDate == nil {
                weekAnchorDate = tiles.first(where: \.isToday)?.date ?? tiles.first?.date ?? .now
            }
            if selectedTileID == nil {
                selectedTileID = tiles.first(where: \.isToday)?.id ?? tiles.first?.id
            }
        }
    }

    private var selectedTile: TrainingDayTile? {
        tiles.first { $0.id == selectedTileID }
    }

    private var selectedDate: Date {
        selectedTile?.date ?? weekAnchorDate ?? .now
    }

    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: weekAnchorDate ?? .now)
    }

    private var weekDays: [Date] {
        guard let weekAnchorDate,
              let interval = calendar.dateInterval(of: .weekOfYear, for: weekAnchorDate) else {
            return []
        }

        return (0..<7).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: interval.start)
        }
    }

    private func moveWeek(by offset: Int) {
        let current = weekAnchorDate ?? .now
        let next = calendar.date(byAdding: .weekOfYear, value: offset, to: current) ?? current
        weekAnchorDate = next
        selectedTileID = tile(for: next)?.id
    }

    private func select(_ date: Date) {
        weekAnchorDate = date
        selectedTileID = tile(for: date)?.id
    }

    private func isSelected(_ date: Date) -> Bool {
        calendar.isDate(date, inSameDayAs: selectedDate)
    }

    private func tile(for date: Date) -> TrainingDayTile? {
        tiles.first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    private func weekArrowButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .frame(width: 34, height: 34)
                .background(AuroraTheme.alabaster.opacity(0.08), in: Circle())
        }
        .buttonStyle(.plain)
    }

    private func stateColor(for tile: TrainingDayTile) -> Color {
        switch tile.state {
        case .completed:
            return AuroraTheme.mint
        case .today:
            return AuroraTheme.cyan
        case .upcoming:
            return AuroraTheme.violet
        case .recovery:
            return AuroraTheme.recoveryAccent
        case .missed:
            return AuroraTheme.tertiaryText
        }
    }
}

private struct MiniWeekDayButton: View {
    let date: Date
    let tile: TrainingDayTile?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Text(weekdayText)
                    .font(.caption2.weight(.black))
                    .foregroundStyle(isSelected ? AuroraTheme.primaryText : AuroraTheme.tertiaryText)

                Text(dayNumber)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(isSelected ? AuroraTheme.onyx : AuroraTheme.primaryText)

                Text(tile?.label ?? "Open")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(isSelected ? AuroraTheme.onyx.opacity(0.70) : AuroraTheme.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.62)

                Circle()
                    .fill(stateColor)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 76)
            .background(backgroundColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? AuroraTheme.cyan.opacity(0.72) : AuroraTheme.alabaster.opacity(0.10), lineWidth: isSelected ? 2 : 1)
            }
        }
        .buttonStyle(.plain)
    }

    private var weekdayText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private var dayNumber: String {
        "\(Calendar.current.component(.day, from: date))"
    }

    private var backgroundColor: Color {
        if isSelected {
            return AuroraTheme.cyan
        }
        if tile?.isToday == true {
            return AuroraTheme.trainingAccent.opacity(0.13)
        }
        return AuroraTheme.alabaster.opacity(0.07)
    }

    private var stateColor: Color {
        guard let tile else {
            return AuroraTheme.tertiaryText.opacity(0.55)
        }

        switch tile.state {
        case .completed:
            return AuroraTheme.mint
        case .today:
            return AuroraTheme.cyan
        case .upcoming:
            return AuroraTheme.violet
        case .recovery:
            return AuroraTheme.recoveryAccent
        case .missed:
            return AuroraTheme.tertiaryText
        }
    }
}

private struct MiniWeekSelectedBubble: View {
    let tile: TrainingDayTile
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(tile.title, systemImage: "scope")
                .font(.subheadline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            Text(tile.focus)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                MabuoCompactStatChip(title: "Day", value: tile.label, accent: AuroraTheme.cyan)
                MabuoCompactStatChip(title: "State", value: tile.state.rawValue.capitalized, accent: accent)
                MabuoCompactStatChip(title: "Fuel", value: tile.fuelSignal ?? "Open", accent: AuroraTheme.gold)
            }
        }
        .padding(12)
        .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(accent.opacity(0.22), lineWidth: 1)
        }
    }
}

private struct MiniWeekOpenBubble: View {
    let date: Date

    var body: some View {
        Text("No rebuild block scheduled for \(formattedDate). Use this as recovery, mobility, or a clean optional check-in.")
            .font(.caption.weight(.semibold))
            .foregroundStyle(AuroraTheme.secondaryText)
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AuroraTheme.alabaster.opacity(0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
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
