import AVFoundation
import XCTest
@testable import RebuildMode

final class PACAudioRouteServiceTests: XCTestCase {
    func testClassifiesAirPodsLikeBluetoothRoutesAsAirPodsReady() {
        let route = PACAudioRouteSnapshot(
            inputPortType: .bluetoothHFP,
            inputName: "Paolo's AirPods Pro",
            outputPortType: .bluetoothA2DP,
            outputName: "Paolo's AirPods Pro"
        )

        let status = PACAudioRouteStatus(snapshot: route)

        XCTAssertTrue(status.isBluetoothAudio)
        XCTAssertTrue(status.isLikelyAirPods)
        XCTAssertEqual(status.headline, "AirPods connected")
        XCTAssertEqual(status.detail, "PAC audio is routed through Paolo's AirPods Pro.")
    }

    func testClassifiesGenericBluetoothWithoutCallingItAirPods() {
        let route = PACAudioRouteSnapshot(
            inputPortType: .bluetoothHFP,
            inputName: "Powerbeats",
            outputPortType: .bluetoothA2DP,
            outputName: "Powerbeats"
        )

        let status = PACAudioRouteStatus(snapshot: route)

        XCTAssertTrue(status.isBluetoothAudio)
        XCTAssertFalse(status.isLikelyAirPods)
        XCTAssertEqual(status.headline, "Bluetooth audio connected")
    }

    func testClassifiesBuiltInRouteAsPhoneAudio() {
        let route = PACAudioRouteSnapshot(
            inputPortType: .builtInMic,
            inputName: "iPhone Microphone",
            outputPortType: .builtInSpeaker,
            outputName: "Speaker"
        )

        let status = PACAudioRouteStatus(snapshot: route)

        XCTAssertFalse(status.isBluetoothAudio)
        XCTAssertFalse(status.isLikelyAirPods)
        XCTAssertEqual(status.headline, "Phone audio active")
        XCTAssertEqual(status.detail, "PAC will use the iPhone microphone and speaker.")
    }
}
