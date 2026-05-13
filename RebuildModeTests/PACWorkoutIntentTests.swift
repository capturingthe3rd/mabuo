import AppIntents
import XCTest
@testable import RebuildMode

final class PACWorkoutIntentTests: XCTestCase {
    func testShortcutProviderExposesPACWorkoutPhrases() {
        let shortcuts = PACAppShortcutsProvider.appShortcuts

        XCTAssertFalse(shortcuts.isEmpty)
        XCTAssertTrue(shortcuts.contains { shortcut in
            String(describing: shortcut).localizedCaseInsensitiveContains("PAC")
        })
    }

    func testIntentTitlesUsePACLanguage() {
        XCTAssertEqual(String(localized: StartPACWorkoutIntent.title), "Start PAC Workout")
        XCTAssertEqual(String(localized: AskPACWhatsNextIntent.title), "Ask PAC What's Next")
        XCTAssertEqual(String(localized: StartRestTimerIntent.title), "Start Rest Timer")
        XCTAssertEqual(String(localized: LogWorkoutSetIntent.title), "Log Workout Set")
        XCTAssertEqual(String(localized: GetSetsLeftIntent.title), "Get Sets Left")
        XCTAssertEqual(String(localized: OpenWorkoutAdjustmentIntent.title), "Open Workout Adjustment")
        XCTAssertEqual(String(localized: OpenPACCommandCenterIntent.title), "Open PAC Command Center")
    }
}
