import AVFoundation
import Observation
import UIKit

/// The sound while the app is open and the reading is unfinished.
///
/// It is quiet while someone is reading. If nothing is touched for `patience` seconds it
/// comes back, in case they fell asleep again.
@Observable
final class AlarmSound {
    static let patience: TimeInterval = 60

    private(set) var isPlaying = false
    private var player: AVAudioPlayer?
    private var lastTouch = Date()
    private var watch: Task<Void, Never>?
    private let fileName: String

    init(tone: AlarmTone) { fileName = tone.filename }

    func start() {
        play()
        UIApplication.shared.isIdleTimerDisabled = true
        watch?.cancel()
        watch = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(2))
                guard let self, !Task.isCancelled else { return }
                if !self.isPlaying, Date().timeIntervalSince(self.lastTouch) > Self.patience { self.play() }
            }
        }
    }

    /// Any touch means they are awake: go quiet and start waiting again.
    func touched() {
        lastTouch = Date()
        if isPlaying { pause() }
    }

    func finish() {
        watch?.cancel()
        watch = nil
        pause()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func play() {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "caf") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        try? AVAudioSession.sharedInstance().setActive(true)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.numberOfLoops = -1
        player?.volume = 0.25
        player?.play()
        player?.setVolume(1, fadeDuration: 20)
        isPlaying = player != nil
    }

    private func pause() {
        player?.stop()
        player = nil
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
