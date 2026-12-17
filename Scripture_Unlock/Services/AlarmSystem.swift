import ActivityKit
import AlarmKit
import AppIntents
import Foundation
import SwiftUI

/// Everything iOS needs to ring once or every week. Saved so a snooze can be set from
/// the lock screen without opening the app.
nonisolated struct RingPlan: Codable, Equatable, Sendable {
    enum When: Codable, Equatable, Sendable {
        case once(Date)
        case weekly(hour: Int, minute: Int, days: [Int])
    }

    /// The slot in iOS. An alarm and its snooze use different slots.
    var ringID: UUID
    /// The alarm this belongs to.
    var alarmID: UUID
    var title: String
    var when: When
    var soundFile: String
    var snoozesLeft: Int
}

/// The part of iOS that rings. A protocol so the rules can be tested without a phone.
protocol AlarmSystem {
    var isAllowed: Bool? { get }          // nil = not asked yet
    func requestAccess() async -> Bool
    func set(_ plan: RingPlan) async throws
    func cancel(_ ringID: UUID)
    /// Silences a ring in progress without removing a weekly alarm.
    func stop(_ ringID: UUID)
    func waitingIDs() throws -> Set<UUID>
    /// Alarms sounding right now.
    func soundingIDs() -> Set<UUID>
    /// Yields each time an alarm is set, starts ringing or is silenced.
    func changes() -> AsyncStream<Void>
}

nonisolated struct ReadingAlarmMetadata: AlarmMetadata, Codable, Hashable, Sendable {
    var alarmID: String
}

struct AlarmKitSystem: AlarmSystem {
    private var manager: AlarmManager { .shared }

    var isAllowed: Bool? {
        switch manager.authorizationState {
        case .authorized: return true
        case .denied: return false
        default: return nil
        }
    }

    func requestAccess() async -> Bool {
        (try? await manager.requestAuthorization()) == .authorized
    }

    func waitingIDs() throws -> Set<UUID> { Set(try manager.alarms.map(\.id)) }
    func soundingIDs() -> Set<UUID> {
        Set(((try? manager.alarms) ?? []).filter { $0.state == .alerting }.map(\.id))
    }
    func changes() -> AsyncStream<Void> {
        AsyncStream { stream in
            let task = Task {
                for await _ in AlarmManager.shared.alarmUpdates { stream.yield() }
                stream.finish()
            }
            stream.onTermination = { _ in task.cancel() }
        }
    }
    func cancel(_ ringID: UUID) { try? manager.cancel(id: ringID) }
    func stop(_ ringID: UUID) { try? manager.stop(id: ringID) }

    func set(_ plan: RingPlan) async throws {
        try? manager.cancel(id: plan.ringID)
        let attributes = AlarmAttributes(
            presentation: AlarmPresentation(alert: Self.alert(plan)),
            metadata: ReadingAlarmMetadata(alarmID: plan.alarmID.uuidString),
            tintColor: Color(red: 0.79, green: 0.66, blue: 0.38)
        )
        _ = try await manager.schedule(id: plan.ringID, configuration: .alarm(
            schedule: Self.schedule(plan.when),
            attributes: attributes,
            stopIntent: StartDevotionIntent(alarmId: plan.alarmID.uuidString),
            secondaryIntent: plan.snoozesLeft > 0
                ? SnoozeAlarmIntent(alarmId: plan.alarmID.uuidString, ringId: plan.ringID.uuidString) : nil,
            sound: .named(plan.soundFile)
        ))
    }

    private static func schedule(_ when: RingPlan.When) -> AlarmKit.Alarm.Schedule {
        switch when {
        case .once(let date):
            return .fixed(date)
        case .weekly(let hour, let minute, let days):
            let names: [Locale.Weekday] = [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
            return .relative(.init(time: .init(hour: hour, minute: minute), repeats: .weekly(days.map { names[$0] })))
        }
    }

    /// Uses the older `stopButton:` form on purpose. The newer one is missing from early
    /// iOS 26.1 builds, where it stops the app from opening at all. iOS ignores the
    /// button on later versions and shows its own.
    @available(iOS, deprecated: 26.1, message: "Kept so the app opens on early iOS 26.1")
    private static func alert(_ plan: RingPlan) -> AlarmPresentation.Alert {
        let stop = AlarmButton(text: "Read", textColor: .white, systemImageName: "book.fill")
        let snooze = AlarmButton(text: "Snooze", textColor: .white, systemImageName: "zzz")
        return AlarmPresentation.Alert(
            title: LocalizedStringResource(stringLiteral: plan.title),
            stopButton: stop,
            secondaryButton: plan.snoozesLeft > 0 ? snooze : nil,
            secondaryButtonBehavior: plan.snoozesLeft > 0 ? .custom : nil
        )
    }
}
