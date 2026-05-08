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
        case .coach: "Train"
        case .meal: "Nutrition"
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
        case .menu: "Mabuo System"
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
            "System controls for the athlete OS: settings, Apple Health, Apple Music, notifications, build status, and future integrations."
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

    var primaryActionTitle: String {
        switch self {
        case .menu:
            ""
        case .versionStatus:
            "Open Progress Board"
        case .notifications:
            "Open Today Command"
        case .coachCommand:
            "Open Train"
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
            .tab(.coach)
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
            return .sheet(.coachCommand)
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
    @State private var selectedTab: AppRootTab = .today
    @State private var previousTab: AppRootTab = .today
    @State private var activeSheet: AppRootSheet?
    @State private var aopState = AopOverlayState()
    @State private var anchoredAopVisible = false
    @State private var isFocusedModePresented = false
    @AppStorage("mabuo.transitionStyle") private var transitionStyleRaw = AppRootTransitionStyle.liquidBlurSwap.rawValue

    var body: some View {
        ZStack {
            AuroraPageBackground()
                .allowsHitTesting(false)

            pageStack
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
        .animation(transitionStyle.animation, value: selectedTab)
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
            ForEach(AppRootTab.allCases, id: \.self) { tab in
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
                onAopEvent: handleAopEvent,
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
                onAopEvent: handleAopEvent,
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
                .blur(radius: blurRadius)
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

    private var blurRadius: CGFloat {
        guard !isSelected else { return 0 }

        switch style {
        case .liquidBlurSwap:
            return isPrevious ? 12 : 10
        case .tabFlow:
            return isPrevious ? 3 : 5
        case .instantSoftCut, .crossDissolve, .containedSlide, .depthPush:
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
