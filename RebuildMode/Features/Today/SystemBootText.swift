import SwiftUI

struct SystemBootText: View {
    let startText: String
    let finalText: String
    let speed: TimeInterval
    let delay: TimeInterval
    let onComplete: () -> Void

    @State private var displayedText: String
    @State private var runID = UUID()

    init(
        startText: String = "SYSTEMS CHECK",
        finalText: String = "MABUO SYSTEM IS ONLINE",
        speed: TimeInterval = 0.035,
        delay: TimeInterval = 0.35,
        onComplete: @escaping () -> Void = {}
    ) {
        self.startText = startText
        self.finalText = finalText
        self.speed = speed
        self.delay = delay
        self.onComplete = onComplete
        _displayedText = State(initialValue: startText)
    }

    var body: some View {
        Text(displayedText)
            .font(.system(size: 24, weight: .bold, design: .monospaced))
            .tracking(1.6)
            .multilineTextAlignment(.center)
            .foregroundStyle(AuroraTheme.primaryText)
            .lineLimit(2)
            .minimumScaleFactor(0.72)
            .contentTransition(.numericText())
            .task(id: runID) {
                await runBootSequence()
            }
            .onChange(of: finalText) { _, _ in
                displayedText = startText
                runID = UUID()
            }
    }

    @MainActor
    private func setDisplayedText(_ text: String) {
        withAnimation(.smooth(duration: min(speed, 0.12))) {
            displayedText = text
        }
    }

    private func runBootSequence() async {
        do {
            try await Task.sleep(nanoseconds: UInt64(max(0, delay) * 1_000_000_000))

            let scrambleSteps = max(8, finalText.count / 2)
            for _ in 0..<scrambleSteps {
                try Task.checkCancellation()
                setDisplayedText(scrambledText(length: finalText.count))
                try await Task.sleep(nanoseconds: UInt64(max(0.01, speed) * 1_000_000_000))
            }

            var resolved = ""
            for character in finalText {
                try Task.checkCancellation()
                resolved.append(character)
                setDisplayedText(resolved)
                try await Task.sleep(nanoseconds: UInt64(max(0.01, speed) * 1_000_000_000))
            }

            try await Task.sleep(nanoseconds: UInt64(0.45 * 1_000_000_000))
            await MainActor.run {
                onComplete()
            }
        } catch is CancellationError {
            return
        } catch {
            await MainActor.run {
                displayedText = finalText
                onComplete()
            }
        }
    }

    private func scrambledText(length: Int) -> String {
        let characters = Array("#@$%&*+01MABUO")
        return String((0..<length).map { _ in characters.randomElement() ?? "#" })
    }
}
