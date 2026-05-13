import SwiftUI

enum AppRootTab: Hashable {
    case today
    case coach
    case meal
    // Legacy route kept for compatibility; Avatar Dashboard is no longer a primary destination.
    case avatar
    case progress

    static let allCases: [AppRootTab] = [.today, .coach, .meal, .progress]

    var title: String {
        switch self {
        case .today: "Today"
        case .coach: "Train"
        case .meal: "Fuel"
        case .avatar: "Legacy"
        case .progress: "Progress"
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
        case .menu: "Mabuo System"
        case .versionStatus: "Mabuo 0.1 MVP"
        case .notifications: "Signal Center"
        case .coachCommand: "PAC Command"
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
            "System controls for the athlete OS: settings, Apple Health, Apple Music, notifications, build status, and future integrations."
        case .versionStatus:
            "Local-first beta with live AI meal scan routing staged through a private backend. HealthKit, MusicKit, videos, and Rebuild Circles are next lanes."
        case .notifications:
            "Upcoming reminders will watch training, meals, water, posture resets, and recovery guardrails without nagging."
        case .coachCommand:
            "Tell PAC what is true today: soreness, time, equipment, mood, or food situation. PAC will help choose the next move."
        case .recoveryCheckIn:
            "First-class reset lane for posture, breathing, water, shoulder care, and low-ego recovery decisions."
        case .habitCheckIn:
            "Daily proof stack for water, eating consistency, posture/breathing, craft, and showing up when motivation is low."
        }
    }

    var primaryActionTitle: String {
        switch self {
        case .menu:
            ""
        case .versionStatus:
            "Open Progress Board"
        case .notifications:
            "Open Today Command"
        case .coachCommand:
            ""
        case .recoveryCheckIn:
            "Open Proof Queue"
        case .habitCheckIn:
            "Open Proof Queue"
        }
    }

    var primaryRoute: AppRootRoute? {
        switch self {
        case .menu:
            nil
        case .versionStatus:
            .tab(.progress)
        case .notifications:
            .tab(.today)
        case .coachCommand:
            nil
        case .recoveryCheckIn, .habitCheckIn:
            .tab(.today)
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
            return .tab(.today)
        }
    }
}

enum AppRootTransitionStyle: String, CaseIterable, Identifiable {
    case instantSoftCut
    case crossDissolve
    case containedSlide
    case depthPush
    case liquidBlurSwap
    case tabFlow

    var id: String { rawValue }

    var title: String {
        switch self {
        case .instantSoftCut: "Instant Soft Cut"
        case .crossDissolve: "Cross Dissolve"
        case .containedSlide: "Contained Slide"
        case .depthPush: "Depth Push"
        case .liquidBlurSwap: "Liquid Blur Swap"
        case .tabFlow: "Tab Flow"
        }
    }

    var caption: String {
        switch self {
        case .instantSoftCut:
            "No page motion. Most stable, least flashy."
        case .crossDissolve:
            "Calm fade between surfaces."
        case .containedSlide:
            "Clean horizontal slide over the fixed aurora shell."
        case .depthPush:
            "New page pushes in while the old page recedes."
        case .liquidBlurSwap:
            "Smooth blur/dim swap for a more futuristic feel."
        case .tabFlow:
            "Soft page swap that lets the bottom tab glow carry the motion."
        }
    }

    var animation: Animation? {
        switch self {
        case .instantSoftCut:
            nil
        case .crossDissolve:
            .easeInOut(duration: 0.22)
        case .containedSlide:
            .smooth(duration: 0.34, extraBounce: 0)
        case .depthPush:
            .smooth(duration: 0.38, extraBounce: 0.02)
        case .liquidBlurSwap:
            .smooth(duration: 0.46, extraBounce: 0)
        case .tabFlow:
            .smooth(duration: 0.30, extraBounce: 0)
        }
    }
}

struct AppRootView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedTab: AppRootTab = .today
    @State private var previousTab: AppRootTab = .today
    @State private var activeSheet: AppRootSheet?
    @State private var aopState = AopOverlayState()
    @State private var anchoredAopVisible = false
    @State private var isFocusedModePresented = false
    @GestureState private var hiddenTabDragOffset: CGFloat = 0
    @AppStorage("mabuo.transitionStyle") private var transitionStyleRaw = AppRootTransitionStyle.containedSlide.rawValue
    private let hiddenTabSwipeThreshold: CGFloat = 42

    var body: some View {
        ZStack {
            AuroraPageBackground()
                .allowsHitTesting(false)

            pageStack
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if !isFocusedModePresented {
                        bottomNavigationSurface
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
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
            }
        }
        .background(AuroraPageBackground())
        .animation(reduceMotion ? nil : AuroraTheme.motionStandard, value: selectedTab)
        .sheet(item: $activeSheet) { sheet in
            MabuoPlaceholderSheet(
                sheet: sheet,
                transitionStyle: transitionStyleBinding,
                onRoute: handleRoute
            )
                .presentationDetents(sheet == .menu ? [.large] : [.medium])
                .presentationDragIndicator(.visible)
        }
        .onAppear {
            handleAopEvent(.pageChanged(selectedTab.aopPage))
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now in
            guard shouldShowFloatingAop else { return }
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

    private var pageStack: some View {
        ZStack {
            ForEach(renderedTabs, id: \.self) { tab in
                pageView(for: tab)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(AuroraPageBackground())
                    .modifier(
                        MabuoRootPageLayerModifier(
                            tab: tab,
                            selectedTab: selectedTab,
                            previousTab: previousTab,
                            style: transitionStyle
                        )
                    )
                    .zIndex(tab == selectedTab ? 2 : tab == previousTab ? 1 : 0)
                    .allowsHitTesting(tab == selectedTab)
                    .accessibilityHidden(tab != selectedTab)
            }
        }
    }

    private var renderedTabs: [AppRootTab] {
        selectedTab == previousTab ? [selectedTab] : [previousTab, selectedTab]
    }

    @ViewBuilder
    private var bottomNavigationSurface: some View {
        HiddenTabSwitcherHandle(
            selectedTab: selectedTab,
            dragOffset: hiddenTabDragOffset,
            onTap: selectNextTabFromHandle
        )
        .simultaneousGesture(hiddenTabSwitcherGesture)
        .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .bottom)))
    }

    private var hiddenTabSwitcherGesture: some Gesture {
        DragGesture(minimumDistance: 12, coordinateSpace: .local)
            .updating($hiddenTabDragOffset) { value, state, _ in
                state = max(-46, min(46, value.translation.width * 0.34))
            }
            .onEnded { value in
                let projectedTravel = value.predictedEndTranslation.width
                let travel = abs(projectedTravel) > abs(value.translation.width) ? projectedTravel : value.translation.width
                guard abs(travel) >= hiddenTabSwipeThreshold else { return }
                selectAdjacentTab(direction: travel < 0 ? 1 : -1)
            }
    }

    @ViewBuilder
    private func pageView(for tab: AppRootTab) -> some View {
        switch tab {
        case .today:
            TodayView(
                onAopEvent: handleAopEvent,
                onRoute: handleRoute
            )
        case .coach:
            CoachView(
                onAopEvent: { event in
                    handleScopedAopEvent(event, from: .coach)
                },
                onAopAnchorVisibilityChanged: { isVisible in
                    guard selectedTab == .coach else { return }
                    handleAopAnchorVisibilityChanged(isVisible)
                },
                onFocusedModeChanged: { isPresented in
                    guard selectedTab == .coach else { return }
                    handleFocusedModeChanged(isPresented)
                }
            )
        case .meal:
            MealScanView(
                onAopEvent: { event in
                    handleScopedAopEvent(event, from: .meal)
                },
                onAopAnchorVisibilityChanged: { isVisible in
                    guard selectedTab == .meal else { return }
                    handleAopAnchorVisibilityChanged(isVisible)
                },
                onFocusedModeChanged: { isPresented in
                    guard selectedTab == .meal else { return }
                    handleFocusedModeChanged(isPresented)
                }
            )
        case .avatar:
            AvatarView(
                onAopAnchorVisibilityChanged: { isVisible in
                    guard selectedTab == .avatar else { return }
                    handleAopAnchorVisibilityChanged(isVisible)
                }
            )
        case .progress:
            ProgressDashboardView()
        }
    }

    private func handleAopEvent(_ event: AopOverlayEvent) {
        withAnimation(AuroraTheme.motionQuick) {
            aopState.react(to: event)
        }
    }

    private func handleScopedAopEvent(_ event: AopOverlayEvent, from tab: AppRootTab) {
        guard selectedTab == tab else { return }
        handleAopEvent(event)
    }

    private var shouldShowFloatingAop: Bool {
        false
    }

    private func handleAopAnchorVisibilityChanged(_ isVisible: Bool) {
        guard selectedTab.hasAnchoredAop, anchoredAopVisible != isVisible else {
            return
        }

        withAnimation(AuroraTheme.motionQuick) {
            anchoredAopVisible = isVisible
        }
    }

    private func handleFocusedModeChanged(_ isPresented: Bool) {
        guard isFocusedModePresented != isPresented else { return }

        withAnimation(AuroraTheme.motionStandard) {
            isFocusedModePresented = isPresented
        }
    }

    private func selectAdjacentTab(direction: Int) {
        guard
            let currentIndex = AppRootTab.allCases.firstIndex(of: selectedTab),
            !AppRootTab.allCases.isEmpty
        else { return }

        let lastIndex = AppRootTab.allCases.count - 1
        let nextIndex = min(max(currentIndex + direction, 0), lastIndex)
        guard nextIndex != currentIndex else {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.45)
            return
        }

        UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.78)
        withAnimation(AuroraTheme.motionStandard) {
            selectTab(AppRootTab.allCases[nextIndex])
        }
    }

    private func selectNextTabFromHandle() {
        guard
            let currentIndex = AppRootTab.allCases.firstIndex(of: selectedTab),
            !AppRootTab.allCases.isEmpty
        else { return }

        let nextIndex = (currentIndex + 1) % AppRootTab.allCases.count
        UIImpactFeedbackGenerator(style: .light).impactOccurred(intensity: 0.62)
        withAnimation(AuroraTheme.motionStandard) {
            selectTab(AppRootTab.allCases[nextIndex])
        }
    }

    private var transitionStyle: AppRootTransitionStyle {
        AppRootTransitionStyle(rawValue: transitionStyleRaw) ?? .containedSlide
    }

    private var transitionStyleBinding: Binding<AppRootTransitionStyle> {
        Binding {
            transitionStyle
        } set: { newStyle in
            transitionStyleRaw = newStyle.rawValue
        }
    }

}

private struct MabuoRootPageLayerModifier: ViewModifier {
    let tab: AppRootTab
    let selectedTab: AppRootTab
    let previousTab: AppRootTab
    let style: AppRootTransitionStyle

    func body(content: Content) -> some View {
        GeometryReader { proxy in
            content
                .offset(x: horizontalOffset(width: proxy.size.width))
                .scaleEffect(scale, anchor: .center)
                .opacity(opacity)
        }
    }

    private var isSelected: Bool {
        tab == selectedTab
    }

    private var isPrevious: Bool {
        tab == previousTab
    }

    private var selectedIndex: Int {
        AppRootTab.allCases.firstIndex(of: selectedTab) ?? 0
    }

    private var previousIndex: Int {
        AppRootTab.allCases.firstIndex(of: previousTab) ?? selectedIndex
    }

    private var tabIndex: Int {
        AppRootTab.allCases.firstIndex(of: tab) ?? 0
    }

    private var movementDirection: CGFloat {
        selectedIndex >= previousIndex ? 1 : -1
    }

    private func horizontalOffset(width: CGFloat) -> CGFloat {
        guard !isSelected else { return 0 }

        switch style {
        case .instantSoftCut, .crossDissolve, .depthPush, .liquidBlurSwap:
            return 0
        case .containedSlide:
            if isPrevious {
                return -movementDirection * width
            }
            return tabIndex > selectedIndex ? width : -width
        case .tabFlow:
            if isPrevious {
                return -movementDirection * min(width * 0.10, 36)
            }
            return tabIndex > selectedIndex ? min(width * 0.10, 36) : -min(width * 0.10, 36)
        }
    }

    private var opacity: Double {
        guard !isSelected else { return 1 }

        switch style {
        case .instantSoftCut:
            return 0
        case .crossDissolve, .containedSlide, .depthPush, .liquidBlurSwap, .tabFlow:
            return 0
        }
    }

    private var scale: CGFloat {
        guard !isSelected else { return 1 }

        switch style {
        case .depthPush:
            return isPrevious ? 0.94 : 1.02
        case .liquidBlurSwap:
            return isPrevious ? 0.985 : 0.992
        case .tabFlow:
            return isPrevious ? 1.012 : 0.98
        case .instantSoftCut, .crossDissolve, .containedSlide:
            return 1
        }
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

private struct HiddenTabSwitcherHandle: View {
    let selectedTab: AppRootTab
    let dragOffset: CGFloat
    let onTap: () -> Void

    private var previewTab: AppRootTab? {
        guard abs(dragOffset) > 12 else { return nil }
        return selectedTab.adjacentTab(direction: dragOffset < 0 ? 1 : -1)
    }

    var body: some View {
        HStack(spacing: 10) {
            sideHint(direction: -1)

            HStack(spacing: 8) {
                Image(systemName: selectedTab.symbolName)
                    .font(.caption.weight(.black))
                    .contentTransition(.symbolEffect(.replace))

                Text(previewTab?.title ?? selectedTab.title)
                    .font(.caption.weight(.black))
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Image(systemName: "arrow.left.and.right")
                    .font(.caption2.weight(.black))
            }
            .foregroundStyle(AuroraTheme.primaryText)
            .padding(.horizontal, 14)
            .frame(height: 36)
            .background(.black.opacity(0.40), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(handleStroke, lineWidth: 1)
            }
            .shadow(color: handleAccent.opacity(0.16), radius: 14, y: 5)
            .offset(x: dragOffset)
            .scaleEffect(abs(dragOffset) > 18 ? 1.025 : 1)

            sideHint(direction: 1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
        .background(.black.opacity(0.08), in: Capsule())
        .contentShape(Capsule())
        .simultaneousGesture(TapGesture().onEnded(onTap))
        .accessibilityLabel("Swipe between Mabuo pages")
        .accessibilityHint("Tap to move to the next page. Swipe left or right to change pages.")
        .animation(AuroraTheme.motionQuick, value: dragOffset)
        .animation(AuroraTheme.motionQuick, value: selectedTab)
    }

    private func sideHint(direction: Int) -> some View {
        let tab = selectedTab.adjacentTab(direction: direction)
        return Image(systemName: tab?.symbolName ?? "circle")
            .font(.caption2.weight(.black))
            .foregroundStyle(tab == nil ? AuroraTheme.tertiaryText.opacity(0.18) : AuroraTheme.tertiaryText.opacity(0.58))
            .frame(width: 22, height: 22)
            .background(AuroraTheme.alabaster.opacity(tab == nil ? 0.025 : 0.07), in: Circle())
            .opacity(abs(dragOffset) > 6 ? 1 : 0.72)
    }

    private var handleAccent: Color {
        previewTab.map { $0.gradientColors.first ?? AuroraTheme.cyan } ?? AuroraTheme.alabaster
    }

    private var handleStroke: Color {
        previewTab == nil ? AuroraTheme.alabaster.opacity(0.14) : handleAccent.opacity(0.42)
    }
}

private extension AppRootTab {
    func adjacentTab(direction: Int) -> AppRootTab? {
        guard let currentIndex = AppRootTab.allCases.firstIndex(of: self) else {
            return nil
        }

        let nextIndex = currentIndex + direction
        guard AppRootTab.allCases.indices.contains(nextIndex) else {
            return nil
        }

        return AppRootTab.allCases[nextIndex]
    }
}

private struct MabuoPlaceholderSheet: View {
    @Environment(\.dismiss) private var dismiss
    let sheet: AppRootSheet
    @Binding var transitionStyle: AppRootTransitionStyle
    let onRoute: (AppRootRoute) -> Void

    var body: some View {
        ZStack {
            AuroraPageBackground()

            ScrollView {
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

                    if sheet == .menu {
                        MabuoSystemPanelView(onRoute: { route in
                            dismiss()
                            DispatchQueue.main.async {
                                onRoute(route)
                            }
                        })
                        MabuoTransitionLabView(selection: $transitionStyle)
                    }

                    if let primaryRoute = sheet.primaryRoute {
                        Button {
                            dismiss()
                            DispatchQueue.main.async {
                                onRoute(primaryRoute)
                            }
                        } label: {
                            Label(sheet.primaryActionTitle, systemImage: primaryRoute.symbolName)
                                .font(.headline.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    LinearGradient(
                                        colors: [AuroraTheme.violet.opacity(0.86), AuroraTheme.magenta.opacity(0.72)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
    }
}

private extension AppRootRoute {
    var symbolName: String {
        switch self {
        case let .tab(tab):
            tab.symbolName
        case let .sheet(sheet):
            sheet.symbolName
        }
    }
}

private struct MabuoSystemPanelView: View {
    let onRoute: (AppRootRoute) -> Void
    @AppStorage("mabuo.pacVoiceMode") private var pacVoiceModeRaw = PACVoiceMode.defaultMode.rawValue
    @AppStorage("mabuo.pacListeningPolicy") private var pacListeningPolicyRaw = PACListeningPolicy.defaultPolicy.rawValue
    @AppStorage("mabuo.aiProviderPreference") private var aiProviderPreferenceRaw = MealAIProviderPreference.auto.rawValue
    @AppStorage("mabuo.aiBackendURL") private var aiBackendURL = "https://mabuo-ai-backend.vercel.app/api/meal-estimate"

    private var pacVoiceMode: PACVoiceMode {
        PACVoiceMode(rawValue: pacVoiceModeRaw) ?? .defaultMode
    }

    private var pacListeningPolicy: PACListeningPolicy {
        PACListeningPolicy(rawValue: pacListeningPolicyRaw) ?? .defaultPolicy
    }

    private var aiProviderPreference: MealAIProviderPreference {
        MealAIProviderPreference(rawValue: aiProviderPreferenceRaw) ?? .auto
    }

    private var localAISnapshot: LocalAIModelSnapshot {
        LocalAIModelManager().snapshot()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("System Panel")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            Text("Quick system controls for the Mabuo athlete OS. These are MVP-ready surfaces for integrations we will deepen later.")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            systemRow(
                title: "Settings",
                detail: "Profile, program, units, and notification preferences.",
                symbolName: "gearshape.fill",
                accent: AuroraTheme.violet
            )

            systemRow(
                title: "Apple Health",
                detail: "Planned bridge for readiness, sleep, steps, and heart metrics.",
                symbolName: "heart.text.square.fill",
                accent: AuroraTheme.mint
            )

            pacControlsPanel

            aiProviderPanel

            systemRow(
                title: "Apple Music",
                detail: "Planned training music controls inside the workout cockpit.",
                symbolName: "music.note.list",
                accent: AuroraTheme.magenta
            )

            Button {
                onRoute(.sheet(.notifications))
            } label: {
                systemRowContent(
                    title: "Notifications",
                    detail: "Training, nutrition, recovery, and proof reminders.",
                    symbolName: "bell.fill",
                    accent: AuroraTheme.gold,
                    trailing: "Open"
                )
            }
            .buttonStyle(.plain)

            Button {
                onRoute(.sheet(.versionStatus))
            } label: {
                systemRowContent(
                    title: "Version Status",
                    detail: "Mabuo 0.1 MVP, local-first simulator build.",
                    symbolName: "shippingbox.fill",
                    accent: AuroraTheme.cyan,
                    trailing: "View"
                )
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
    }

    private var pacControlsPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            PACStatusRow(
                cue: PACCommandCue(
                    context: .settings,
                    state: pacListeningPolicy == .muted ? .muted : .online,
                    headline: "PAC voice controls",
                    detail: "\(pacVoiceMode.title). \(pacListeningPolicy.title)."
                ),
                compact: true
            )

            Text("PAC is being prepared as Mabuo's voice-native coach system. This version keeps listening explicit and user-controlled.")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            pacVoiceModePicker
            pacListeningPolicyPicker
            airPodsSiriGuidance
        }
        .padding(10)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.18), lineWidth: 1)
        }
    }

    private var pacVoiceModePicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Voice Mode")
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
                ForEach(PACVoiceMode.allCases) { mode in
                    Button {
                        pacVoiceModeRaw = mode.rawValue
                    } label: {
                        Text(mode.title)
                            .font(.caption2.weight(.black))
                            .foregroundStyle(pacVoiceMode == mode ? .black : AuroraTheme.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 30)
                            .background(pacVoiceMode == mode ? AuroraTheme.cyan : .white.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var pacListeningPolicyPicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Listening")
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
                ForEach(PACListeningPolicy.allCases) { policy in
                    Button {
                        pacListeningPolicyRaw = policy.rawValue
                    } label: {
                        Text(policy.title)
                            .font(.caption2.weight(.black))
                            .foregroundStyle(pacListeningPolicy == policy ? .black : AuroraTheme.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 30)
                            .background(pacListeningPolicy == policy ? AuroraTheme.cyan : .white.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var airPodsSiriGuidance: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("AirPods + Siri")
                .font(.caption.weight(.black))
                .textCase(.uppercase)
                .foregroundStyle(AuroraTheme.tertiaryText)

            Text("For the most native flow, wear AirPods, start a Mabuo workout, then use Talk to PAC or Siri shortcuts like \"Start PAC workout\" and \"Log set in Mabuo.\" PAC does not use a custom wake word and only listens after an explicit action.")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

            Label("Listening remains tap-to-talk by default.", systemImage: "mic.badge.plus")
                .font(.caption.weight(.black))
                .foregroundStyle(AuroraTheme.cyan)
        }
        .padding(.top, 2)
    }

    private var aiProviderPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "brain.head.profile")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.cyan)
                    .frame(width: 34, height: 34)
                    .background(AuroraTheme.cyan.opacity(0.13), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                VStack(alignment: .leading, spacing: 3) {
                    Text("Meal AI")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("Auto checks Food Memory first, then Anthropic, with OpenAI as optional fallback.")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
                ForEach(MealAIProviderPreference.allCases) { preference in
                    Button {
                        aiProviderPreferenceRaw = preference.rawValue
                    } label: {
                        Text(preference.title)
                            .font(.caption.weight(.black))
                            .foregroundStyle(aiProviderPreference == preference ? .black : AuroraTheme.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 32)
                            .background(aiProviderPreference == preference ? AuroraTheme.cyan : .white.opacity(0.08), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }

            TextField("Vercel endpoint", text: $aiBackendURL)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.primaryText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .keyboardType(.URL)
                .padding(.horizontal, 10)
                .frame(height: 34)
                .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(.white.opacity(0.10), lineWidth: 1)
                }

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: localAIStatusSymbol)
                    .font(.caption.weight(.black))
                    .foregroundStyle(localAIStatusColor)
                    .frame(width: 24, height: 24)
                    .background(localAIStatusColor.opacity(0.12), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(localAISnapshot.status.title)
                        .font(.caption.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text("\(localAISnapshot.modelName). \(localAISnapshot.status.detail)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(9)
            .background(.black.opacity(0.12), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            Text(aiBackendURL.isEmpty ? "Backend not set" : "Backend connected when your Vercel URL is live.")
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.tertiaryText)
                .lineLimit(2)
        }
        .padding(10)
        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(AuroraTheme.cyan.opacity(0.18), lineWidth: 1)
        }
    }

    private var localAIStatusColor: Color {
        switch localAISnapshot.status {
        case .ready:
            return AuroraTheme.mint
        case .missingModel:
            return AuroraTheme.gold
        case .runtimeUnavailable:
            return AuroraTheme.magenta
        }
    }

    private var localAIStatusSymbol: String {
        switch localAISnapshot.status {
        case .ready:
            return "checkmark.seal.fill"
        case .missingModel:
            return "arrow.down.circle.fill"
        case .runtimeUnavailable:
            return "exclamationmark.triangle.fill"
        }
    }

    private func systemRow(title: String, detail: String, symbolName: String, accent: Color) -> some View {
        systemRowContent(title: title, detail: detail, symbolName: symbolName, accent: accent, trailing: "Soon")
    }

    private func systemRowContent(title: String, detail: String, symbolName: String, accent: Color, trailing: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: symbolName)
                .font(.headline.weight(.bold))
                .foregroundStyle(accent)
                .frame(width: 34, height: 34)
                .background(accent.opacity(0.13), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(detail)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Text(trailing)
                .font(.caption2.weight(.black))
                .foregroundStyle(AuroraTheme.tertiaryText)
                .padding(.horizontal, 8)
                .frame(height: 24)
                .background(.white.opacity(0.08), in: Capsule())
        }
        .padding(10)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.white.opacity(0.09), lineWidth: 1)
        }
    }
}

private struct MabuoTransitionLabView: View {
    @Binding var selection: AppRootTransitionStyle

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Transition Lab")
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)

            Text("Pick one, close the menu, then tap between pages to feel it.")
                .font(.caption.weight(.semibold))
                .foregroundStyle(AuroraTheme.secondaryText)

            ForEach(AppRootTransitionStyle.allCases) { style in
                Button {
                    selection = style
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: selection == style ? "checkmark.circle.fill" : "circle")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(selection == style ? AuroraTheme.mint : AuroraTheme.secondaryText)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(style.title)
                                .font(.subheadline.weight(.black))
                                .foregroundStyle(AuroraTheme.primaryText)
                            Text(style.caption)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(AuroraTheme.secondaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 8)
                    }
                    .padding(12)
                    .background(.white.opacity(selection == style ? 0.13 : 0.07), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke((selection == style ? AuroraTheme.mint : Color.white).opacity(0.16), lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(.black.opacity(0.18), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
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
