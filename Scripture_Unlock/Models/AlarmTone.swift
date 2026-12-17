import Foundation
import AVFoundation

// MARK: - AlarmTone

/// One of the 10 alarm sounds in the app. We made them ourselves with
/// `tools/make_tones.py`, so no licence applies.
///
/// `id` is what each saved alarm stores, so it never changes: the ids still carry the
/// names of the first sounds, which were replaced in 2026-12. `filename` is the .caf
/// file in Resources/Sounds/.
struct AlarmTone: Identifiable, Equatable {
    let id:          String   // stored as Alarm.toneIdentifier — never rename
    let filename:    String   // without extension — matches *.caf in bundle
    let displayName: String   // shown in the picker

    // MARK: - All tones

    static let all: [AlarmTone] = [
        AlarmTone(id: "alarm_digital_pure", filename: "tone_digital",       displayName: "Digital"),
        AlarmTone(id: "alarm_beep_close",   filename: "tone_classic_beep",  displayName: "Classic Beep"),
        AlarmTone(id: "alarm_clock_1",      filename: "tone_alarm_clock",   displayName: "Alarm Clock"),
        AlarmTone(id: "alarm_clock_2",      filename: "tone_loud_clock",    displayName: "Loud Clock"),
        AlarmTone(id: "alarm_clock_3",      filename: "tone_morning_bells", displayName: "Morning Bells"),
        AlarmTone(id: "alarm_personal",     filename: "tone_gentle_rise",   displayName: "Gentle Rise"),
        AlarmTone(id: "alarm_air_raid",     filename: "tone_rising_alert",  displayName: "Rising Alert"),
        AlarmTone(id: "alarm_siren_loop",   filename: "tone_siren",         displayName: "Siren"),
        AlarmTone(id: "alarm_siren_fade",   filename: "tone_wailing_siren", displayName: "Wailing Siren"),
        AlarmTone(id: "alarm_church_bell",  filename: "tone_church_bell",   displayName: "Church Bell"),
    ]

    static func find(id: String) -> AlarmTone {
        all.first { $0.id == id } ?? all[0]
    }
}

// MARK: - Preview player

/// Plays a short preview of an AlarmTone using AVAudioPlayer.
@Observable
final class TonePreviewPlayer {
    static let shared = TonePreviewPlayer()
    private init() {}

    private var player: AVAudioPlayer?
    private(set) var playingId: String?

    func preview(_ tone: AlarmTone) {
        stop()
        guard let url = Bundle.main.url(forResource: tone.filename, withExtension: "caf") else {
            print("[TonePreviewPlayer] Missing bundle file: \(tone.filename).caf")
            return
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
            playingId = tone.id
        } catch {
            print("[TonePreviewPlayer] Error: \(error)")
        }
    }

    func stop() {
        player?.stop()
        player    = nil
        playingId = nil
    }
}
