import XCTest
@testable import RebuildMode

final class PACWorkoutConversationModelsTests: XCTestCase {
    func testActionChipTitlesAreWorkoutFriendly() {
        XCTAssertEqual(PACWorkoutActionChip(action: .logSet).title, "Log Set")
        XCTAssertEqual(PACWorkoutActionChip(action: .logRPE(8)).title, "Log RPE 8")
        XCTAssertEqual(PACWorkoutActionChip(action: .dropLoad).title, "Drop Load")
        XCTAssertEqual(PACWorkoutActionChip(action: .keepWeight).title, "Keep Weight")
        XCTAssertEqual(PACWorkoutActionChip(action: .startRest).title, "Start Rest")
        XCTAssertEqual(PACWorkoutActionChip(action: .openCurrentExercise).title, "Open Controls")
        XCTAssertEqual(PACWorkoutActionChip(action: .skipExercise).title, "Skip Move")
        XCTAssertEqual(PACWorkoutActionChip(action: .addNote).title, "Add Note")
    }

    func testMessageFactoryBuildsPACActionResponse() {
        let message = PACWorkoutConversationMessage.pac(
            "8 sets left.",
            actions: [.init(action: .startRest)]
        )

        XCTAssertFalse(message.isUser)
        XCTAssertEqual(message.text, "8 sets left.")
        XCTAssertEqual(message.actions.map(\.title), ["Start Rest"])
    }
}
