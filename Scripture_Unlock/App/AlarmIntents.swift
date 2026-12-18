import AppIntents
import Foundation

// The two buttons on the ringing alarm. The type names are kept from earlier versions so
// alarms set before an update still work.

/// Main button: opens the app on today's reading.
struct StartDevotionIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Start reading"
    static var openAppWhenRun: Bool { true }
    static var isDiscoverable: Bool { false }

    @Parameter(title: "Alarm") var alarmId: String

    init() { alarmId = "" }
    init(alarmId: String) { self.alarmId = alarmId }

    @MainActor
    func perform() async throws -> some IntentResult {
        AlarmCenter.shared.noteRing(alarmID: alarmId)
        return .result()
    }
}

/// Snooze: sets a real alarm for a few minutes later, without opening the app.
struct SnoozeAlarmIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Snooze"
    static var openAppWhenRun: Bool { false }
    static var isDiscoverable: Bool { false }

    @Parameter(title: "Alarm") var alarmId: String
    @Parameter(title: "Ring") var ringId: String?

    init() { alarmId = "" }
    init(alarmId: String, ringId: String) {
        self.alarmId = alarmId
        self.ringId = ringId
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        guard let alarmID = UUID(uuidString: alarmId) else { return .result() }
        try await AlarmCenter.shared.snooze(alarmID: alarmID, ringID: ringId.flatMap(UUID.init) ?? alarmID)
        return .result()
    }
}
