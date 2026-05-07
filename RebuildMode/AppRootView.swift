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

struct AppRootView: View {
    @State private var selectedTab: AppRootTab = .today
    @State private var aopState = AopOverlayState()
    @State private var anchoredAopVisible = false

    var body: some View {
        ZStack {
            activeTabView
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                MabuoGradientTabBar(selectedTab: $selectedTab)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .padding(.bottom, 8)
                }

            if shouldShowFloatingAop {
                AopOverlayView(
                    state: aopState,
                    edgeOverride: selectedTab.hasAnchoredAop ? .bottomTrailing : nil
                )
                .transition(.scale(scale: 0.75).combined(with: .opacity))
            }
        }
        .onChange(of: selectedTab) { _, newTab in
            anchoredAopVisible = false
            handleAopEvent(.pageChanged(newTab.aopPage))
        }
        .onAppear {
            handleAopEvent(.pageChanged(selectedTab.aopPage))
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now in
            aopState.tick(now: now)
        }
    }

    private func selectTab(_ tab: AppRootTab) {
        selectedTab = tab
    }

    @ViewBuilder
    private var activeTabView: some View {
        switch selectedTab {
        case .today:
            TodayView(
                onAopEvent: handleAopEvent,
                onQuickNavigation: selectTab
            )
        case .coach:
            CoachView(
                onAopEvent: handleAopEvent,
                onAopAnchorVisibilityChanged: handleAopAnchorVisibilityChanged
            )
        case .meal:
            MealScanView(
                onAopEvent: handleAopEvent,
                onAopAnchorVisibilityChanged: handleAopAnchorVisibilityChanged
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
        !selectedTab.hasAnchoredAop || !anchoredAopVisible
    }

    private func handleAopAnchorVisibilityChanged(_ isVisible: Bool) {
        guard selectedTab.hasAnchoredAop, anchoredAopVisible != isVisible else {
            return
        }

        withAnimation(.snappy) {
            anchoredAopVisible = isVisible
        }
    }
}

private struct MabuoGradientTabBar: View {
    @Binding var selectedTab: AppRootTab

    var body: some View {
        HStack(spacing: 8) {
            ForEach(AppRootTab.allCases, id: \.self) { tab in
                MabuoGradientTabButton(
                    tab: tab,
                    isSelected: selectedTab == tab
                ) {
                    withAnimation(.spring(response: 0.36, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background {
            Capsule()
                .fill(.white.opacity(0.10))
                .background(.ultraThinMaterial, in: Capsule())
        }
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.12), radius: 12, y: 6)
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
            .frame(width: isSelected ? 104 : 44, height: 46)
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
