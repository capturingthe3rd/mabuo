import AppIntents
import Foundation

struct StartPACWorkoutIntent: AppIntent {
    static var title: LocalizedStringResource = "Start PAC Workout"
    static var description = IntentDescription("Open Mabuo to start the next PAC-guided workout.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo. Start the next PAC workout when ready.")
    }
}

struct AskPACWhatsNextIntent: AppIntent {
    static var title: LocalizedStringResource = "Ask PAC What's Next"
    static var description = IntentDescription("Open Mabuo so PAC can show the next training move.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening PAC command center.")
    }
}

struct StartRestTimerIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Rest Timer"
    static var description = IntentDescription("Open Mabuo to start or confirm a rest timer.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo to the PAC rest timer.")
    }
}

struct LogWorkoutSetIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Workout Set"
    static var description = IntentDescription("Open Mabuo to log the next workout set.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo to log your set with PAC.")
    }
}

struct GetSetsLeftIntent: AppIntent {
    static var title: LocalizedStringResource = "Get Sets Left"
    static var description = IntentDescription("Open Mabuo to check remaining workout sets.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo so PAC can check the session.")
    }
}

struct OpenWorkoutAdjustmentIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Workout Adjustment"
    static var description = IntentDescription("Open Mabuo to adjust the current workout.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening Mabuo workout adjustments.")
    }
}

struct OpenPACCommandCenterIntent: AppIntent {
    static var title: LocalizedStringResource = "Open PAC Command Center"
    static var description = IntentDescription("Open Mabuo to the PAC command center.")
    static var openAppWhenRun = true

    func perform() async throws -> some IntentResult {
        .result(dialog: "Opening PAC command center.")
    }
}

struct PACAppShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartPACWorkoutIntent(),
            phrases: [
                "Start PAC workout in \(.applicationName)",
                "Start Mabuo workout with \(.applicationName)"
            ],
            shortTitle: "Start PAC Workout",
            systemImageName: "figure.strengthtraining.traditional"
        )
        AppShortcut(
            intent: AskPACWhatsNextIntent(),
            phrases: [
                "Ask PAC what's next in \(.applicationName)",
                "What's next in \(.applicationName)"
            ],
            shortTitle: "Ask PAC",
            systemImageName: "sparkles"
        )
        AppShortcut(
            intent: StartRestTimerIntent(),
            phrases: ["Start rest timer in \(.applicationName)"],
            shortTitle: "Start Rest",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: LogWorkoutSetIntent(),
            phrases: ["Log set in \(.applicationName)"],
            shortTitle: "Log Set",
            systemImageName: "checkmark.seal.fill"
        )
        AppShortcut(
            intent: GetSetsLeftIntent(),
            phrases: ["How many sets left in \(.applicationName)"],
            shortTitle: "Sets Left",
            systemImageName: "list.number"
        )
        AppShortcut(
            intent: OpenWorkoutAdjustmentIntent(),
            phrases: ["Adjust workout in \(.applicationName)"],
            shortTitle: "Adjust Workout",
            systemImageName: "slider.horizontal.3"
        )
        AppShortcut(
            intent: OpenPACCommandCenterIntent(),
            phrases: ["Open PAC command center in \(.applicationName)"],
            shortTitle: "PAC Command",
            systemImageName: "waveform"
        )
    }
}
