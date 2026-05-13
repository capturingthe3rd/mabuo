import AVFoundation
import Combine
import Foundation

@MainActor
protocol PACAudioRouting: AnyObject {
    var status: PACAudioRouteStatus { get }
    func configureForPACListening()
    func deactivatePACAudio()
}

struct PACAudioRouteSnapshot: Equatable {
    var inputPortType: AVAudioSession.Port?
    var inputName: String?
    var outputPortType: AVAudioSession.Port?
    var outputName: String?

    static let phone = PACAudioRouteSnapshot(
        inputPortType: .builtInMic,
        inputName: "iPhone Microphone",
        outputPortType: .builtInSpeaker,
        outputName: "Speaker"
    )
}

struct PACAudioRouteStatus: Equatable {
    var snapshot: PACAudioRouteSnapshot

    var isBluetoothAudio: Bool {
        let inputIsBluetooth = Self.isBluetoothPort(snapshot.inputPortType)
        let outputIsBluetooth = Self.isBluetoothPort(snapshot.outputPortType)
        return inputIsBluetooth || outputIsBluetooth
    }

    var isLikelyAirPods: Bool {
        let routeNames = [snapshot.inputName, snapshot.outputName]
            .compactMap { $0?.lowercased() }
            .joined(separator: " ")

        return routeNames.contains("airpods")
    }

    var headline: String {
        if isLikelyAirPods { return "AirPods connected" }
        if isBluetoothAudio { return "Bluetooth audio connected" }
        return "Phone audio active"
    }

    var detail: String {
        if isLikelyAirPods {
            return "PAC audio is routed through \(snapshot.outputName ?? "AirPods")."
        }

        if isBluetoothAudio {
            return "PAC will use \(snapshot.outputName ?? "Bluetooth audio") when iOS allows it."
        }

        return "PAC will use the iPhone microphone and speaker."
    }

    private static func isBluetoothPort(_ port: AVAudioSession.Port?) -> Bool {
        port == .bluetoothHFP || port == .bluetoothA2DP || port == .bluetoothLE
    }
}

@MainActor
final class PACAudioRouteService: ObservableObject {
    @Published private(set) var status: PACAudioRouteStatus

    private let audioSession: AVAudioSession
    private var observer: NSObjectProtocol?

    init(audioSession: AVAudioSession = .sharedInstance()) {
        self.audioSession = audioSession
        self.status = PACAudioRouteStatus(snapshot: Self.snapshot(from: audioSession.currentRoute))
        observer = NotificationCenter.default.addObserver(
            forName: AVAudioSession.routeChangeNotification,
            object: audioSession,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.refresh()
            }
        }
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    func refresh() {
        status = PACAudioRouteStatus(snapshot: Self.snapshot(from: audioSession.currentRoute))
    }

    func configureForPACListening() {
        var options: AVAudioSession.CategoryOptions = [
            .duckOthers,
            .allowBluetoothHFP,
            .allowBluetoothA2DP,
            .defaultToSpeaker
        ]

        if #available(iOS 26.0, *) {
            options.insert(.bluetoothHighQualityRecording)
        }

        try? audioSession.setCategory(.playAndRecord, mode: .measurement, options: options)
        try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    }

    func deactivatePACAudio() {
        try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
    }

    private static func snapshot(from route: AVAudioSessionRouteDescription) -> PACAudioRouteSnapshot {
        PACAudioRouteSnapshot(
            inputPortType: route.inputs.first?.portType,
            inputName: route.inputs.first?.portName,
            outputPortType: route.outputs.first?.portType,
            outputName: route.outputs.first?.portName
        )
    }
}

extension PACAudioRouteService: PACAudioRouting {}
