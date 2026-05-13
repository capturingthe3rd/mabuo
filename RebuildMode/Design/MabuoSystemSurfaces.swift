import SwiftUI

struct MabuoOneScreenTabScaffold<Content: View>: View {
    let title: String
    let subtitle: String
    var symbolName: String = "sparkles"
    var accent: Color = AuroraTheme.cyan
    @ViewBuilder var content: Content

    init(
        title: String,
        subtitle: String,
        symbolName: String = "sparkles",
        accent: Color = AuroraTheme.cyan,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.accent = accent
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: symbolName)
                        .font(.caption.weight(.black))
                        .foregroundStyle(accent)

                    Text(title)
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(AuroraTheme.secondaryText)

                    Spacer(minLength: 0)
                }

                Text(subtitle)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                content
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .padding(.bottom, 34)
        }
    }
}

struct MabuoPrimaryActionCard<Content: View>: View {
    let title: String
    let subtitle: String
    let actionTitle: String
    var symbolName: String = "arrow.up.right"
    var accent: Color = AuroraTheme.cyan
    var action: () -> Void
    @ViewBuilder var content: Content

    init(
        title: String,
        subtitle: String,
        actionTitle: String,
        symbolName: String = "arrow.up.right",
        accent: Color = AuroraTheme.cyan,
        action: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.actionTitle = actionTitle
        self.symbolName = symbolName
        self.accent = accent
        self.action = action
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.title3.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)
                        .minimumScaleFactor(0.76)

                    Text(subtitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .lineLimit(2)
                }

                Spacer(minLength: 0)

                Image(systemName: symbolName)
                    .font(.headline.weight(.black))
                    .foregroundStyle(accent)
                    .frame(width: 42, height: 42)
                    .background(AuroraTheme.alabaster.opacity(0.10), in: Circle())
            }

            content

            Button(action: action) {
                Text(actionTitle)
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.onyx)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .auroraGlassCard(cornerRadius: 20, opacity: 0.10)
    }
}

struct MabuoDetailActionRow: View {
    let title: String
    let subtitle: String
    var symbolName: String = "chevron.right"
    var accent: Color = AuroraTheme.blueSlate
    var isActive: Bool = false
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: symbolName)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(accent)
                    .frame(width: 30, height: 30)
                    .background(AuroraTheme.alabaster.opacity(0.08), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(subtitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Image(systemName: isActive ? "chevron.up" : "chevron.down")
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .rotationEffect(.degrees(isActive ? 0 : -90))
            }
            .padding(12)
            .background(AuroraTheme.alabaster.opacity(isActive ? 0.105 : 0.075), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isActive ? accent.opacity(0.32) : AuroraTheme.alabaster.opacity(0.10), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .animation(AuroraTheme.motionQuick, value: isActive)
    }
}

struct MabuoInlineDisclosurePanel<Content: View>: View {
    let title: String
    let subtitle: String
    var symbolName: String = "sparkles"
    var accent: Color = AuroraTheme.cyan
    @ViewBuilder var content: Content

    init(
        title: String,
        subtitle: String,
        symbolName: String = "sparkles",
        accent: Color = AuroraTheme.cyan,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.accent = accent
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: symbolName)
                    .font(.caption.weight(.black))
                    .foregroundStyle(accent)
                    .frame(width: 28, height: 28)
                    .background(accent.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                    Text(subtitle)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AuroraTheme.secondaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            content
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AuroraTheme.alabaster.opacity(0.085), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(accent.opacity(0.22), lineWidth: 1)
        }
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .scale(scale: 0.985, anchor: .top)),
            removal: .opacity.combined(with: .scale(scale: 0.98, anchor: .top))
        ))
    }
}

struct MabuoCompactStatChip: View {
    let title: String
    let value: String
    var accent: Color = AuroraTheme.cyan

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.headline.weight(.black))
                .foregroundStyle(AuroraTheme.primaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(AuroraTheme.secondaryText)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(accent.opacity(0.24), lineWidth: 1)
        }
    }
}

struct MabuoSystemStatusSurface: View {
    let title: String
    let status: String
    var symbolName: String = "waveform.path.ecg"
    var accent: Color = AuroraTheme.cyan

    var body: some View {
        HStack(spacing: 12) {
            AuroraIconBadge(symbolName: symbolName, accent: accent)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.tertiaryText)

                Text(status)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)
            }

            Spacer(minLength: 0)
        }
        .auroraGlassCard(cornerRadius: 18, opacity: 0.10)
    }
}

struct MabuoGlassSegmentedControl<Selection: Hashable>: View {
    let options: [Selection]
    @Binding var selection: Selection
    var title: (Selection) -> String

    init(
        options: [Selection],
        selection: Binding<Selection>,
        title: @escaping (Selection) -> String
    ) {
        self.options = options
        self._selection = selection
        self.title = title
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options, id: \.self) { option in
                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        selection = option
                    }
                } label: {
                    Text(title(option))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(selection == option ? AuroraTheme.primaryText : AuroraTheme.secondaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.72)
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background(selection == option ? Color.white.opacity(0.16) : Color.clear, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(.white.opacity(0.08), in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
    }
}

struct MabuoLayeredProofGrid: View {
    let days: [ProofDaySummary]

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ForEach(days) { day in
                VStack(spacing: 3) {
                    Spacer(minLength: 0)

                    ForEach(day.completedLanes, id: \.self) { lane in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(AuroraTheme.accent(for: lane))
                            .frame(height: 7)
                    }
                }
                .frame(width: 24, height: 72)
                .padding(.vertical, 6)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(alignment: .bottom) {
                    if day.completedLanes.isEmpty {
                        Circle()
                            .fill(AuroraTheme.tertiaryText.opacity(0.6))
                            .frame(width: 4, height: 4)
                            .padding(.bottom, 8)
                    }
                }
            }
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        }
    }
}

struct MabuoMetricPill: View {
    let label: String
    let value: String
    var symbolName: String = "sparkles"
    var accent: Color = AuroraTheme.violet

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbolName)
                .font(.caption.weight(.bold))
                .foregroundStyle(accent)

            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .lineLimit(1)

                Text(value)
                    .font(.caption.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(.white.opacity(0.09), in: Capsule())
        .overlay {
            Capsule()
                .stroke(accent.opacity(0.26), lineWidth: 1)
        }
    }
}

struct MabuoVisualHeaderSurface<Accessory: View>: View {
    let eyebrow: String
    let title: String
    let subtitle: String
    var accent: Color = AuroraTheme.cyan
    @ViewBuilder var accessory: Accessory

    init(
        eyebrow: String,
        title: String,
        subtitle: String,
        accent: Color = AuroraTheme.cyan,
        @ViewBuilder accessory: () -> Accessory
    ) {
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.accent = accent
        self.accessory = accessory()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(eyebrow)
                        .font(.caption.weight(.black))
                        .textCase(.uppercase)
                        .foregroundStyle(accent)

                    Text(title)
                        .font(.title2.weight(.black))
                        .foregroundStyle(AuroraTheme.primaryText)
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                }

                Spacer(minLength: 0)
                accessory
            }

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(AuroraTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white.opacity(0.10))
                .overlay(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(accent.opacity(0.14))
                        .frame(width: 120, height: 86)
                        .blur(radius: 34)
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        }
    }
}

extension MabuoVisualHeaderSurface where Accessory == EmptyView {
    init(
        eyebrow: String,
        title: String,
        subtitle: String,
        accent: Color = AuroraTheme.cyan
    ) {
        self.eyebrow = eyebrow
        self.title = title
        self.subtitle = subtitle
        self.accent = accent
        self.accessory = EmptyView()
    }
}

enum MabuoAdaptiveDensity {
    case compact
    case regular
    case expanded

    var horizontalPadding: CGFloat {
        switch self {
        case .compact: 10
        case .regular: 14
        case .expanded: 18
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .compact: 8
        case .regular: 12
        case .expanded: 16
        }
    }

    var itemSpacing: CGFloat {
        switch self {
        case .compact: 8
        case .regular: 12
        case .expanded: 16
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .compact: 12
        case .regular: 16
        case .expanded: 20
        }
    }

    static func forHeight(_ height: CGFloat) -> MabuoAdaptiveDensity {
        if height < 640 {
            return .compact
        }

        if height > 820 {
            return .expanded
        }

        return .regular
    }
}

struct MabuoAdaptiveDensitySurface<Content: View>: View {
    var density: MabuoAdaptiveDensity = .regular
    var accent: Color = AuroraTheme.blueSlate
    var isActive: Bool = false
    @ViewBuilder var content: Content

    init(
        density: MabuoAdaptiveDensity = .regular,
        accent: Color = AuroraTheme.blueSlate,
        isActive: Bool = false,
        @ViewBuilder content: () -> Content
    ) {
        self.density = density
        self.accent = accent
        self.isActive = isActive
        self.content = content()
    }

    var body: some View {
        content
            .padding(.horizontal, density.horizontalPadding)
            .padding(.vertical, density.verticalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AuroraTheme.alabaster.opacity(isActive ? 0.105 : 0.075), in: RoundedRectangle(cornerRadius: density.cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: density.cornerRadius, style: .continuous)
                    .stroke(isActive ? accent.opacity(0.30) : AuroraTheme.alabaster.opacity(0.11), lineWidth: 1)
            }
    }
}

struct MabuoCommandPaletteMorphShell<Collapsed: View, Expanded: View>: View {
    @Binding var isExpanded: Bool
    var accent: Color = AuroraTheme.cyan
    @ViewBuilder var collapsed: Collapsed
    @ViewBuilder var expanded: Expanded
    @Namespace private var namespace

    init(
        isExpanded: Binding<Bool>,
        accent: Color = AuroraTheme.cyan,
        @ViewBuilder collapsed: () -> Collapsed,
        @ViewBuilder expanded: () -> Expanded
    ) {
        self._isExpanded = isExpanded
        self.accent = accent
        self.collapsed = collapsed()
        self.expanded = expanded()
    }

    var body: some View {
        Group {
            if isExpanded {
                VStack(alignment: .leading, spacing: 12) {
                    expanded
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(surfaceBackground(cornerRadius: 20))
                .matchedGeometryEffect(id: "mabuo-command-palette", in: namespace)
                .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .top)))
            } else {
                Button {
                    withAnimation(.snappy(duration: 0.26)) {
                        isExpanded = true
                    }
                } label: {
                    collapsed
                        .padding(.horizontal, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: 50)
                        .background(surfaceBackground(cornerRadius: 18))
                }
                .buttonStyle(.plain)
                .matchedGeometryEffect(id: "mabuo-command-palette", in: namespace)
                .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .bottom)))
            }
        }
        .animation(.snappy(duration: 0.26), value: isExpanded)
    }

    private func surfaceBackground(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(AuroraTheme.alabaster.opacity(isExpanded ? 0.11 : 0.085))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(accent.opacity(isExpanded ? 0.30 : 0.20), lineWidth: 1)
            }
    }
}

struct MabuoCommandPaletteAction: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbolName: String
    var accent: Color

    init(
        id: String = UUID().uuidString,
        title: String,
        subtitle: String,
        symbolName: String = "arrow.up.right",
        accent: Color = AuroraTheme.cyan
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.accent = accent
    }
}

struct MabuoInlineCommandPalette: View {
    let title: String
    let placeholder: String
    @Binding var query: String
    let actions: [MabuoCommandPaletteAction]
    var accent: Color = AuroraTheme.cyan
    var onSubmit: () -> Void = {}
    var onSelect: (MabuoCommandPaletteAction) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 9) {
                Image(systemName: "command")
                    .font(.caption.weight(.black))
                    .foregroundStyle(accent)

                Text(title)
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.secondaryText)

                Spacer(minLength: 0)
            }

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AuroraTheme.tertiaryText)

                TextField(placeholder, text: $query)
                    .textInputAutocapitalization(.sentences)
                    .submitLabel(.done)
                    .foregroundStyle(AuroraTheme.primaryText)
                    .font(.subheadline.weight(.semibold))
                    .onSubmit(onSubmit)
            }
            .padding(.horizontal, 12)
            .frame(height: 42)
            .background(AuroraTheme.onyx.opacity(0.34), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .stroke(AuroraTheme.alabaster.opacity(0.12), lineWidth: 1)
            }

            VStack(spacing: 7) {
                ForEach(actions) { action in
                    Button {
                        onSelect(action)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: action.symbolName)
                                .font(.caption.weight(.black))
                                .foregroundStyle(action.accent)
                                .frame(width: 28, height: 28)
                                .background(action.accent.opacity(0.12), in: Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(action.title)
                                    .font(.subheadline.weight(.black))
                                    .foregroundStyle(AuroraTheme.primaryText)
                                    .lineLimit(1)

                                Text(action.subtitle)
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(AuroraTheme.secondaryText)
                                    .lineLimit(1)
                            }

                            Spacer(minLength: 0)

                            Image(systemName: "return")
                                .font(.caption2.weight(.black))
                                .foregroundStyle(AuroraTheme.tertiaryText)
                        }
                        .padding(10)
                        .background(AuroraTheme.alabaster.opacity(0.065), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(14)
        .background(AuroraTheme.alabaster.opacity(0.095), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(accent.opacity(0.24), lineWidth: 1)
        }
    }
}

struct MabuoSplitCellAction: Identifiable, Hashable {
    let id: String
    let title: String
    let symbolName: String
    var accent: Color

    init(
        id: String = UUID().uuidString,
        title: String,
        symbolName: String,
        accent: Color = AuroraTheme.blueSlate
    ) {
        self.id = id
        self.title = title
        self.symbolName = symbolName
        self.accent = accent
    }
}

struct MabuoSplitCell<Leading: View>: View {
    let title: String
    let subtitle: String
    let actions: [MabuoSplitCellAction]
    var accent: Color = AuroraTheme.blueSlate
    var density: MabuoAdaptiveDensity = .regular
    var onSelect: (MabuoSplitCellAction) -> Void
    @ViewBuilder var leading: Leading

    init(
        title: String,
        subtitle: String,
        actions: [MabuoSplitCellAction],
        accent: Color = AuroraTheme.blueSlate,
        density: MabuoAdaptiveDensity = .regular,
        onSelect: @escaping (MabuoSplitCellAction) -> Void,
        @ViewBuilder leading: () -> Leading
    ) {
        self.title = title
        self.subtitle = subtitle
        self.actions = actions
        self.accent = accent
        self.density = density
        self.onSelect = onSelect
        self.leading = leading()
    }

    var body: some View {
        HStack(spacing: density.itemSpacing) {
            leading

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)

                Text(subtitle)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AuroraTheme.secondaryText)
                    .lineLimit(2)
            }

            Spacer(minLength: 0)

            HStack(spacing: 6) {
                ForEach(actions) { action in
                    Button {
                        onSelect(action)
                    } label: {
                        Image(systemName: action.symbolName)
                            .font(.caption.weight(.black))
                            .foregroundStyle(action.accent)
                            .frame(width: 34, height: 34)
                            .background(AuroraTheme.alabaster.opacity(0.085), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                            .accessibilityLabel(action.title)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, density.horizontalPadding)
        .padding(.vertical, density.verticalPadding)
        .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: density.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: density.cornerRadius, style: .continuous)
                .stroke(accent.opacity(0.18), lineWidth: 1)
        }
    }
}

extension MabuoSplitCell where Leading == AuroraIconBadge {
    init(
        title: String,
        subtitle: String,
        symbolName: String,
        actions: [MabuoSplitCellAction],
        accent: Color = AuroraTheme.blueSlate,
        density: MabuoAdaptiveDensity = .regular,
        onSelect: @escaping (MabuoSplitCellAction) -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.actions = actions
        self.accent = accent
        self.density = density
        self.onSelect = onSelect
        self.leading = AuroraIconBadge(symbolName: symbolName, accent: accent)
    }
}

struct MabuoTimelineRibbonItem: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let progress: Double
    let symbolName: String
    var accent: Color

    init(
        id: String = UUID().uuidString,
        title: String,
        subtitle: String,
        progress: Double,
        symbolName: String = "circle.fill",
        accent: Color = AuroraTheme.cyan
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.progress = min(max(progress, 0), 1)
        self.symbolName = symbolName
        self.accent = accent
    }
}

struct MabuoTimelineRibbon: View {
    let items: [MabuoTimelineRibbonItem]
    var activeID: MabuoTimelineRibbonItem.ID?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    MabuoTimelineRibbonNode(item: item, isActive: item.id == activeID)

                    if index < items.count - 1 {
                        Capsule()
                            .fill(AuroraTheme.alabaster.opacity(0.14))
                            .frame(width: 28, height: 3)
                            .padding(.top, 18)
                            .overlay(alignment: .leading) {
                                Capsule()
                                    .fill(item.accent.opacity(0.72))
                                    .frame(width: 28 * item.progress, height: 3)
                                    .padding(.top, 18)
                            }
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

private struct MabuoTimelineRibbonNode: View {
    let item: MabuoTimelineRibbonItem
    let isActive: Bool

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: item.symbolName)
                .font(.caption.weight(.black))
                .foregroundStyle(isActive ? AuroraTheme.onyx : item.accent)
                .frame(width: 38, height: 38)
                .background(isActive ? item.accent : AuroraTheme.alabaster.opacity(0.085), in: Circle())
                .overlay {
                    Circle()
                        .stroke(item.accent.opacity(isActive ? 0.52 : 0.22), lineWidth: 1)
                }

            VStack(spacing: 2) {
                Text(item.title)
                    .font(.caption2.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)

                Text(item.subtitle)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AuroraTheme.tertiaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .frame(width: 64)
        }
    }
}

struct MabuoGestureScrubber: View {
    let label: String
    let unit: String
    @Binding var value: Double
    var range: ClosedRange<Double>
    var step: Double = 1
    var accent: Color = AuroraTheme.cyan

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .font(.caption.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.secondaryText)

                Spacer(minLength: 0)

                Text("\(formattedValue) \(unit)")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AuroraTheme.alabaster.opacity(0.12))

                    Capsule()
                        .fill(accent.opacity(0.74))
                        .frame(width: max(20, proxy.size.width * progress))

                    Circle()
                        .fill(AuroraTheme.primaryText)
                        .frame(width: 22, height: 22)
                        .shadow(color: accent.opacity(0.30), radius: 8, y: 3)
                        .offset(x: max(0, proxy.size.width * progress - 11))
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            updateValue(at: gesture.location.x, width: proxy.size.width)
                        }
                )
            }
            .frame(height: 24)
        }
        .padding(12)
        .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(accent.opacity(0.22), lineWidth: 1)
        }
    }

    private var progress: Double {
        guard range.upperBound > range.lowerBound else {
            return 0
        }

        return min(max((value - range.lowerBound) / (range.upperBound - range.lowerBound), 0), 1)
    }

    private var formattedValue: String {
        let roundedValue = rounded(value)

        if roundedValue.rounded() == roundedValue {
            return String(Int(roundedValue))
        }

        return String(format: "%.1f", roundedValue)
    }

    private func updateValue(at locationX: CGFloat, width: CGFloat) {
        guard width > 0 else {
            return
        }

        let rawProgress = min(max(Double(locationX / width), 0), 1)
        let rawValue = range.lowerBound + (range.upperBound - range.lowerBound) * rawProgress
        value = rounded(rawValue)
    }

    private func rounded(_ rawValue: Double) -> Double {
        guard step > 0 else {
            return min(max(rawValue, range.lowerBound), range.upperBound)
        }

        let stepped = (rawValue / step).rounded() * step
        return min(max(stepped, range.lowerBound), range.upperBound)
    }
}

struct MabuoCompactNumericStepper: View {
    let label: String
    let unit: String
    @Binding var value: Double
    var range: ClosedRange<Double>
    var step: Double = 1
    var accent: Color = AuroraTheme.cyan

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption2.weight(.black))
                    .textCase(.uppercase)
                    .foregroundStyle(AuroraTheme.tertiaryText)

                Text("\(formattedValue) \(unit)")
                    .font(.headline.weight(.black))
                    .foregroundStyle(AuroraTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }

            Spacer(minLength: 0)

            stepButton(symbolName: "minus", delta: -step)
            stepButton(symbolName: "plus", delta: step)
        }
        .padding(10)
        .background(AuroraTheme.alabaster.opacity(0.075), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(accent.opacity(0.20), lineWidth: 1)
        }
    }

    private var formattedValue: String {
        if value.rounded() == value {
            return String(Int(value))
        }

        return String(format: "%.1f", value)
    }

    private func stepButton(symbolName: String, delta: Double) -> some View {
        Button {
            withAnimation(.snappy(duration: 0.18)) {
                value = min(max(value + delta, range.lowerBound), range.upperBound)
            }
        } label: {
            Image(systemName: symbolName)
                .font(.caption.weight(.black))
                .foregroundStyle(accent)
                .frame(width: 34, height: 34)
                .background(AuroraTheme.alabaster.opacity(0.09), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct MabuoProofRipple: View {
    var trigger: Bool
    var accent: Color = AuroraTheme.mint

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(accent.opacity(trigger ? 0 : 0.30), lineWidth: 1)
                    .scaleEffect(trigger ? 1.8 + Double(index) * 0.22 : 0.52 + Double(index) * 0.10)
                    .opacity(trigger ? 0 : 1)
                    .animation(.easeOut(duration: 0.58).delay(Double(index) * 0.07), value: trigger)
            }
        }
        .frame(width: 44, height: 44)
        .allowsHitTesting(false)
    }
}

struct MabuoProofRippleModifier: ViewModifier {
    var trigger: Bool
    var accent: Color = AuroraTheme.mint

    func body(content: Content) -> some View {
        content
            .overlay {
                MabuoProofRipple(trigger: trigger, accent: accent)
            }
    }
}

extension View {
    func mabuoProofRipple(trigger: Bool, accent: Color = AuroraTheme.mint) -> some View {
        modifier(MabuoProofRippleModifier(trigger: trigger, accent: accent))
    }
}

struct MabuoMetabolicFlow: View {
    var proteinProgress: Double
    var carbProgress: Double
    var energyProgress: Double
    var accent: Color = AuroraTheme.gold

    var body: some View {
        VStack(spacing: 6) {
            flowLane(progress: proteinProgress, color: AuroraTheme.mint)
            flowLane(progress: carbProgress, color: AuroraTheme.cyan)
            flowLane(progress: energyProgress, color: accent)
        }
        .padding(10)
        .background(AuroraTheme.alabaster.opacity(0.065), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(accent.opacity(0.18), lineWidth: 1)
        }
    }

    private func flowLane(progress: Double, color: Color) -> some View {
        GeometryReader { proxy in
            Capsule()
                .fill(AuroraTheme.alabaster.opacity(0.10))
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.32), color.opacity(0.86)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: proxy.size.width * min(max(progress, 0), 1))
                }
        }
        .frame(height: 7)
    }
}

struct MabuoExecutionGhostModifier: ViewModifier {
    var isVisible: Bool
    var accent: Color = AuroraTheme.cyan
    var label: String = ""

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topTrailing) {
                if isVisible {
                    HStack(spacing: 6) {
                        Image(systemName: "bolt.badge.clock.fill")
                            .font(.caption2.weight(.black))

                        if !label.isEmpty {
                            Text(label)
                                .font(.caption2.weight(.black))
                                .lineLimit(1)
                        }
                    }
                    .foregroundStyle(accent)
                    .padding(.horizontal, 8)
                    .frame(height: 24)
                    .background(AuroraTheme.onyx.opacity(0.72), in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(accent.opacity(0.26), lineWidth: 1)
                    }
                    .padding(8)
                    .transition(.opacity.combined(with: .scale(scale: 0.94, anchor: .topTrailing)))
                }
            }
            .animation(.snappy(duration: 0.20), value: isVisible)
    }
}

extension View {
    func mabuoExecutionGhost(isVisible: Bool, accent: Color = AuroraTheme.cyan, label: String = "") -> some View {
        modifier(MabuoExecutionGhostModifier(isVisible: isVisible, accent: accent, label: label))
    }
}

struct MabuoRitualConfirmationButton: View {
    let title: String
    let confirmationTitle: String
    var symbolName: String = "checkmark"
    var accent: Color = AuroraTheme.mint
    var isArmed: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: isArmed ? "checkmark.seal.fill" : symbolName)
                    .font(.subheadline.weight(.black))

                Text(isArmed ? confirmationTitle : title)
                    .font(.subheadline.weight(.black))
                    .lineLimit(1)
                    .minimumScaleFactor(0.72)
            }
            .foregroundStyle(isArmed ? AuroraTheme.onyx : accent)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(isArmed ? accent : AuroraTheme.alabaster.opacity(0.085), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(accent.opacity(isArmed ? 0.48 : 0.24), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .mabuoProofRipple(trigger: isArmed, accent: accent)
        .animation(.snappy(duration: 0.20), value: isArmed)
    }
}
