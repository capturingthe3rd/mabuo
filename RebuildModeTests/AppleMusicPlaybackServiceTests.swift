import MediaPlayer
import XCTest
@testable import RebuildMode

@MainActor
final class AppleMusicPlaybackServiceTests: XCTestCase {
    func testSnapshotUsesCurrentTrackAndPlaybackState() {
        let player = SpyAppleMusicPlayer(
            playbackState: .playing,
            nowPlayingTitle: "Workout Song",
            nowPlayingArtist: "Training Artist"
        )
        let service = AppleMusicPlaybackService(
            player: player,
            authorizationStatusProvider: { .authorized }
        )

        XCTAssertEqual(service.snapshot.title, "Workout Song")
        XCTAssertEqual(service.snapshot.artist, "Training Artist")
        XCTAssertTrue(service.snapshot.isPlaying)
        XCTAssertTrue(service.isAuthorized)
    }

    func testTogglePlaybackPausesAndRefreshesWhenPlaying() {
        let player = SpyAppleMusicPlayer(playbackState: .playing)
        let service = AppleMusicPlaybackService(
            player: player,
            authorizationStatusProvider: { .authorized }
        )

        service.togglePlayback()

        XCTAssertTrue(player.didPause)
        XCTAssertFalse(service.snapshot.isPlaying)
    }

    func testTogglePlaybackRequestsAccessWhenUnauthorized() async {
        let player = SpyAppleMusicPlayer(playbackState: .paused)
        var didRequestAccess = false
        let service = AppleMusicPlaybackService(
            player: player,
            authorizationStatusProvider: { .notDetermined },
            authorizationRequester: { completion in
                didRequestAccess = true
                completion(.authorized)
            }
        )

        service.togglePlayback()
        await Task.yield()

        XCTAssertTrue(didRequestAccess)
        XCTAssertFalse(player.didPlay)
        XCTAssertTrue(service.isAuthorized)
    }

    func testTrackButtonsUseSystemPlayerWhenAuthorized() {
        let player = SpyAppleMusicPlayer(playbackState: .paused)
        let service = AppleMusicPlaybackService(
            player: player,
            authorizationStatusProvider: { .authorized }
        )

        service.previousTrack()
        service.nextTrack()

        XCTAssertTrue(player.didSkipPrevious)
        XCTAssertTrue(player.didSkipNext)
    }
}

@MainActor
private final class SpyAppleMusicPlayer: AppleMusicPlayerControlling {
    var playbackState: MPMusicPlaybackState
    var nowPlayingTitle: String?
    var nowPlayingArtist: String?
    private(set) var didPlay = false
    private(set) var didPause = false
    private(set) var didSkipNext = false
    private(set) var didSkipPrevious = false

    init(
        playbackState: MPMusicPlaybackState,
        nowPlayingTitle: String? = nil,
        nowPlayingArtist: String? = nil
    ) {
        self.playbackState = playbackState
        self.nowPlayingTitle = nowPlayingTitle
        self.nowPlayingArtist = nowPlayingArtist
    }

    func play() {
        didPlay = true
        playbackState = .playing
    }

    func pause() {
        didPause = true
        playbackState = .paused
    }

    func skipToNextItem() {
        didSkipNext = true
    }

    func skipToPreviousItem() {
        didSkipPrevious = true
    }
}
