import SwiftUI

struct TodayMetricTile: View {
    let title: String
    let value: String
    let caption: String
    let symbolName: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: symbolName)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(accent)
                Spacer()
            }

            Text(value)
                .font(.system(size: 36, weight: .black, design: .rounded))
                .foregroundStyle(AuroraTheme.primaryText)
                .contentTransition(.numericText())

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AuroraTheme.primaryText)
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(AuroraTheme.secondaryText)
            }
        }
        .minFrameHeight(136)
        .frame(maxWidth: .infinity, alignment: .leading)
        .auroraGlassCard(cornerRadius: 20, opacity: 0.10)
    }
}

private extension View {
    func minFrameHeight(_ height: CGFloat) -> some View {
        frame(minHeight: height, alignment: .topLeading)
    }
}
