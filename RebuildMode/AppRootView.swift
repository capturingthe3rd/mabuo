import SwiftUI

enum AppRootTab: Hashable {
    case today
    case coach
    case meal
    case avatar
    case progress

    static let allCases: [AppRootTab] = [.today, .coach, .meal, .avatar, .progress]

    var title: String {
        switch self {
        case .today: "Today"
        case .coach: "Coach"
        case .meal: "Meal"
        case .avatar: "Aop"
        case .progress: "Stats"
        }
    }

    var symbolName: String {
        switch self {
        case .today: "bolt.heart.fill"
        case .coach: "figure.strengthtraining.traditional"
        case .meal: "camera.viewfinder"
        case .avatar: "sparkles"
        case .progress: "chart.line.uptrend.xyaxis"
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .today: [AuroraTheme.violet, AuroraTheme.magenta]
        case .coach: [AuroraTheme.cyan, AuroraTheme.violet]
        case .meal: [AuroraTheme.gold, AuroraTheme.magenta]
        case .avatar: [AuroraTheme.mint, AuroraTheme.cyan]
        case .progress: [AuroraTheme.violet, AuroraTheme.gold]
        }
    }

    var hasAnchoredAop: Bool {
        switch self {
        case .coach, .meal, .avatar:
            true
        case .today, .progress:
            false
        }
    }

    var aopPage: AopOverlayPage {
        switch self {
        case .today: .today
        case .coach: .coach
        case .meal: .meals
        case .avatar: .avatar
        case .progress: .progress
        }
    }
}

enum AppRootSheet: String, CaseIterable, Identifiable, Equatable {
    case menu
    case versionStatus
    case notifications
    case coachCommand
    case recoveryCheckIn
    case habitCheckIn

    var id: String { rawValue }

    var title: String {
        switch self {
        case .menu: "Mabuo Menu"
        case .versionStatus: "Mabuo 0.1 MVP"
        case .notifications: "Signal Center"
        case .coachCommand: "Coach Command"
        case .recoveryCheckIn: "Recovery Reset"
        case .habitCheckIn: "Discipline Stack"
        }
    }

    var symbolName: String {
        switch self {
        case .menu: "line.3.horizontal"
        case .versionStatus: "shippingbox.fill"
        case .notifications: "bell.fill"
        case .coachCommand: "sparkles"
        case .recoveryCheckIn: "lungs.fill"
        case .habitCheckIn: "checkmark.seal.fill"
        }
    }

    var message: String {
        switch self {
        case .menu:
            "Future home for profile, program settings, Apple Health, Apple Music, and Mabuo system controls."
        case .versionStatus:
            "Local-first simulator MVP. CloudKit, real AI, HealthKit, MusicKit, videos, and Rebuild Circles are staged for later lanes."
        case .notifications:
            "Upcoming reminders will watch training, meals, water, posture resets, and recovery guardrails without nagging."
        case .coachCommand:
            "Tell Mabuo what is true today: soreness, time, equipment, mood, or food situation. The coach will adjust the next move."
        case .recoveryCheckIn:
            "First-class reset lane for posture, breathing, water, shoulder care, and low-ego recovery decisions."
        case .habitCheckIn:
            "Daily proof stack for water, eating consistency, posture/breathing, craft, and showing up when motivation is low."
        }
    }
}

enum AppRootRoute: Equatable {
    case tab(AppRootTab)
    case sheet(AppRootSheet)

    static func quickActionRoute(for action: TodayQuickAction) -> AppRootRoute {
        switch action {
        case .train:
            return .tab(.coach)
        case .mealScan:
            return .tab(.meal)
        case .recovery:
            return .sheet(.recoveryCheckIn)
        case .habits:
            return .sheet(.habitCheckIn)
        case .coachCommand:
            return .sheet(.coachCommand)
        }
    }
}

struct AppRootView: View {
    @State private var selectedTab: AppRootTab = .today
    @State private var previousTab: AppRootTab = .today
    @State private var activeSheet: AppRootSheet?
    @State private var aopState = AopOverlayState()
    @State private var anchoredAopVisible = false
    @State private var isFocusedModePresented = false

    var body: some View {
        ZStack {
            AuroraPageBackground()
                .allowsHitTesting(false)

            activeTabView
                .id(selectedTab)
                .background(AuroraPageBackground())
                .transition(pageTransition)
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if !isFocusedModePresented {
                        MabuoGradientTabBar(selectedTab: selectedTab, onSelectTab: selectTab)
                            .padding(.horizontal, 20)
                            .padding(.top, 4)
                            .padding(.bottom, 6)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }

            if shouldShowFloatingAop {
                AopOverlayView(
                    state: aopState,
                    edgeOverride: selectedTab.hasAnchoredAop ? .bottomTrailing : nil
                )
                .transition(.scale(scale: 0.75).combined(with: .opacity))
            }
        }
        .background(AuroraPageBackground())
        .clipped()
        .animation(.smooth(duration: 0.34, extraBounce: 0), value: selectedTab)
        .sheet(item: $activeSheet) { sheet in
            MabuoPlaceholderSheet(sheet: sheet)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .onAppear {
            handleAopEvent(.pageChanged(selectedTab.aopPage))
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now in
            aopState.tick(now: now)
        }
    }

    private func selectTab(_ tab: AppRootTab) {
        guard tab != selectedTab else { return }
        previousTab = selectedTab
        selectedTab = tab
        anchoredAopVisible = false
        isFocusedModePresented = false
        handleAopEvent(.pageChanged(tab.aopPage))
    }

    private func handleRoute(_ route: AppRootRoute) {
        switch route {
        case let .tab(tab):
            selectTab(tab)
        case let .sheet(sheet):
            activeSheet = sheet
        }
    }

    @ViewBuilder
    private var activeTabView: some View {
        switch selectedTab {
        case .today:
            TodayView(
                onAopEvent: handleAopEvent,
                onRoute: handleRoute
            )
        case .coach:
            CoachView(
                onAopEvent: handleAopEvent,
                onAopAnchorVisibilityChanged: handleAopAnchorVisibilityChanged,
                onFocusedModeChanged: handleFocusedModeChanged
            )
        case .meal:
            MealScanView(
                onAopEvent: handleAopEvent,
                onAopAnchorVisibilityChanged: handleAopAnchorVisibilityChanged,
                onFocusedModeChanged: handleFocusedModeChanged
            )
        case .avatar:
            AvatarView(onAopAnchorVisibilityChanged: handleAopAnchorVisibilityChanged)
        case .progress:
            ProgressDashboardView()
        }
    }

    private func handleAopEvent(_ event: AopOverlayEvent) {
        withAnimation(.snappy) {
            aopState.react(to: event)
        }
    }

    private var shouldShowFloatingAop: Bool {
        !isFocusedModePresented && (!selectedTab.hasAnchoredAop || !anchoredAopVisible)
    }

    private func handleAopAnchorVisibilityChanged(_ isVisible: Bool) {
        guard selectedTab.hasAnchoredAop, anchoredAopVisible != isVisible else {
            return
        }

        withAnimation(.snappy) {
            anchoredAopVisible = isVisible
        }
    }

    private func handleFocusedModeChanged(_ isPresented: Bool) {
        guard isFocusedModePresented != isPresented else { return }

        withAnimation(.spring(response: 0.28, dampingFraction: 0.9)) {
            isFocusedModePresented = isPresented
        }
    }

    private var pageTransition: AnyTransition {
        let tabs = AppRootTab.allCases
        let selectedIndex = tabs.firstIndex(of: selectedTab) ?? 0
        let previousIndex = tabs.firstIndex(of: previousTab) ?? selectedIndex
        let insertionEdge: Edge = selectedIndex >= previousIndex ? .trailing : .leading
        let removalEdge: Edge = selectedIndex >= previousIndex ? .leading : .trailing

        return .asymmetric(
            insertion: .move(edge: insertionEdge),
            removal: .move(edge: removalEdge)
        )
    }
}

private struct MabuoGradientTabBar: View {
    let selectedTab: AppRootTab
    let onSelectTab: (AppRootTab) -> Void

    var body: some View {
        HStack(spacing: 6) {
            ForEach(AppRootTab.allCases, id: \.self) { tab in
                MabuoGradientTabButton(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    onSelectTab(tab)
                }
            }
        }
        .padding(6)
        .background(.black.opacity(0.18), in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.14), radius: 9, y: 5)
    }
}

private struct MabuoPlaceholderSheet: View {
    let sheet: AppRootSheet

    var body: some View {
        ZStack {
            AuroraPageBackground()

            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: sheet.symbolName)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .frame(width: 48, height: 48)
                    .background(
                        LinearGradient(
                            colors: [AuroraTheme.violet.opacity(0.84), AuroraTheme.magenta.opacity(0.72)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: Circle()
                    )

                Text(sheet.title)
                    .font(.title.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)

                Text(sheet.message)
                    .font(.body)
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

private struct MabuoGradientTabButton: View {
    let tab: AppRootTab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: isSelected ? 7 : 0) {
                Image(systemName: tab.symbolName)
                    .font(.system(size: 17, weight: .bold))
                    .frame(width: 22, height: 22)

                if isSelected {
                    Text(tab.title)
                        .font(.caption.weight(.black))
                        .lineLimit(1)
                        .transition(.scale(scale: 0.72).combined(with: .opacity))
                }
            }
            .foregroundStyle(isSelected ? AuroraTheme.primaryText : AuroraTheme.secondaryText)
            .frame(width: isSelected ? 98 : 42, height: 42)
            .background {
                if isSelected {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: tab.gradientColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: tab.gradientColors.last?.opacity(0.34) ?? .clear, radius: 12, y: 6)
                } else {
                    Capsule()
                        .fill(.white.opacity(0.045))
                }
            }
            .overlay {
                Capsule()
                    .stroke(.white.opacity(isSelected ? 0.20 : 0.08), lineWidth: 1)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
    }
}

#Preview {
    AppRootView()
}
