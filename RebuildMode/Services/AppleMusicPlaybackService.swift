import Foundation
import MediaPlayer

struct AppleMusicPlaybackSnapshot: Equatable {
    var title: String
    var artist: String
    var isPlaying: Bool

    static let empty = AppleMusicPlaybackSnapshot(
        title: "Apple Music",
        artist: "No track selected",
        isPlaying: false
    )
}

@MainActor
protocol AppleMusicPlayerControlling: AnyObject {
    var playbackState: MPMusicPlaybackState { get }
    var nowPlayingTitle: String? { get }
    var nowPlayingArtist: String? { get }
    func play()
    func pause()
    func skipToNextItem()
    func skipToPreviousItem()
}

@MainActor
final class SystemAppleMusicPlayerController: AppleMusicPlayerControlling {
    private let player = MPMusicPlayerController.systemMusicPlayer

    var playbackState: MPMusicPlaybackState {
        player.playbackState
    }

    var nowPlayingTitle: String? {
        player.nowPlayingItem?.title
    }

    var nowPlayingArtist: String? {
        player.nowPlayingItem?.artist
    }

    func play() {
        player.play()
    }

    func pause() {
        player.pause()
    }

    func skipToNextItem() {
        player.skipToNextItem()
    }

    func skipToPreviousItem() {
        player.skipToPreviousItem()
    }
}

@MainActor
final class AppleMusicPlaybackService: ObservableObject {
    typealias AuthorizationStatusProvider = () -> MPMediaLibraryAuthorizationStatus
    typealias AuthorizationRequester = (@escaping (MPMediaLibraryAuthorizationStatus) -> Void) -> Void

    @Published private(set) var authorizationStatus: MPMediaLibraryAuthorizationStatus
    @Published private(set) var snapshot: AppleMusicPlaybackSnapshot

    private let player: any AppleMusicPlayerControlling
    private let authorizationStatusProvider: AuthorizationStatusProvider
    private let authorizationRequester: AuthorizationRequester

    init(
        player: (any AppleMusicPlayerControlling)? = nil,
        authorizationStatusProvider: @escaping AuthorizationStatusProvider = { MPMediaLibrary.authorizationStatus() },
        authorizationRequester: @escaping AuthorizationRequester = { completion in
            MPMediaLibrary.requestAuthorization(completion)
        }
    ) {
        self.player = player ?? SystemAppleMusicPlayerController()
        self.authorizationStatusProvider = authorizationStatusProvider
        self.authorizationRequester = authorizationRequester
        self.authorizationStatus = authorizationStatusProvider()
        self.snapshot = Self.snapshot(from: self.player)
    }

    var isAuthorized: Bool {
        authorizationStatus == .authorized
    }

    func requestAccess() {
        authorizationRequester { [weak self] status in
            Task { @MainActor in
                guard let self else { return }
                self.authorizationStatus = status
                self.snapshot = Self.snapshot(from: self.player)
            }
        }
    }

    func refresh() {
        authorizationStatus = authorizationStatusProvider()
        snapshot = Self.snapshot(from: player)
    }

    func togglePlayback() {
        guard isAuthorized else {
            requestAccess()
            return
        }

        if snapshot.isPlaying {
            player.pause()
        } else {
            player.play()
        }
        refresh()
    }

    func nextTrack() {
        guard isAuthorized else {
            requestAccess()
            return
        }
        player.skipToNextItem()
        refresh()
    }

    func previousTrack() {
        guard isAuthorized else {
            requestAccess()
            return
        }
        player.skipToPreviousItem()
        refresh()
    }

    private static func snapshot(from player: any AppleMusicPlayerControlling) -> AppleMusicPlaybackSnapshot {
        AppleMusicPlaybackSnapshot(
            title: player.nowPlayingTitle ?? "Apple Music",
            artist: player.nowPlayingArtist ?? "No track selected",
            isPlaying: player.playbackState == .playing
        )
    }
}
