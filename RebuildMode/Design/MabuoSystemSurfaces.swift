import SwiftUI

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
