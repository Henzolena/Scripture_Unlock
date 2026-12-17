import Foundation
import Observation

/// The one place that decides what rings and when.
///
/// Each alarm has two slots in iOS:
/// - its own slot, which holds the weekly or one-time alarm and is never reused
/// - a follow-up slot, for a snooze or for leaving before the reading is finished
/// So nothing that happens in the morning can erase next week's alarm.
///
/// Each slot also has backups that ring one, two and three minutes later. The iPhone's power
/// button silences an alarm without telling the app, so without them one press would skip
/// the reading. Starting to read or snoozing cancels them.
@Observable
final class AlarmCenter {
    static let shared = AlarmCenter()

    static let snoozeMinutes = 5
    /// How long to wait before ringing again when someone leaves mid-reading. Then it stops.
    static let returnDelays: [TimeInterval] = [15, 60, 180]
    /// When the backups ring. iOS sets weekly alarms to the minute, so one is the shortest.
    static let backupMinutes = [1, 2, 3]
    /// Opening the app this soon after silencing an alarm goes to the reading.
    static let missedWindow: TimeInterval = 15 * 60
    /// A ring older than this is no longer treated as "still waiting to be read".
    static let ringLifetime: TimeInterval = 2 * 60 * 60

    /// Nil until the user has been asked.
    private(set) var isAllowed: Bool?
    /// Set when iOS refused to set an alarm. Shown to the user, never hidden.
    private(set) var problem: String?
    /// The alarm that rang and is waiting for its reading.
    private(set) var ringing: Alarm?
    private var returns = 0

    @ObservationIgnored private let system: AlarmSystem
    @ObservationIgnored private let store: UserDefaults

    init(system: AlarmSystem = AlarmKitSystem(), store: UserDefaults = .standard) {
        self.system = system
        self.store = store
        isAllowed = system.isAllowed
    }

    // MARK: - Permission

    func requestAccess() async {
        isAllowed = await system.requestAccess()
    }

    // MARK: - Setting alarms

    /// Call after an alarm is created, changed, or switched on or off.
    @discardableResult
    func save(_ alarm: Alarm, now: Date = Date()) async -> Bool {
        cancelFollowUp(alarm.id)
        cancelBackups(alarm.id)
        guard alarm.isEnabled else {
            system.cancel(alarm.id)
            return true
        }
        if isAllowed != true { await requestAccess() }
        guard isAllowed == true else { return false }
        guard let next = alarm.nextTime(after: now) else { return false }
        alarm.ringDate = alarm.repeats ? nil : next
        let plan = plan(for: alarm, next: next)
        do {
            try await system.set(plan)
            remember(plan)
            markHandled(alarm.id, now)
            problem = nil
            await setBackups(for: plan, now: now)
            return true
        } catch {
            problem = "\(alarm.title) could not be set. Turn it off and on again, or restart your device."
            return false
        }
    }

    func remove(_ alarm: Alarm) {
        system.cancel(alarm.id)
        cancelBackups(alarm.id)
        cancelFollowUp(alarm.id)
        for key in [Self.planKey(alarm.id), Self.handledKey(alarm.id), "backups-\(alarm.id)", "snoozesLeft-\(alarm.id)"] {
            store.removeObject(forKey: key)
        }
    }

    /// Call when the app opens. Turns off one-time alarms that have rung, sets any alarm
    /// iOS has lost, and clears leftovers. Working alarms are not touched, except once
    /// after an app update.
    func checkAll(_ alarms: [Alarm], build: String, now: Date = Date()) async {
        isAllowed = system.isAllowed
        for alarm in alarms where alarm.isEnabled && !alarm.repeats {
            if let date = alarm.ringDate, date <= now, ringing?.id != alarm.id, savedRing(now: now) != alarm.id,
               !isWaiting(Self.followUpID(alarm.id)) {
                alarm.isEnabled = false
            }
        }
        guard isAllowed == true, let waiting = try? system.waitingIDs() else { return }
        let updated = store.string(forKey: "alarmsSetByBuild") != build
        for alarm in alarms where alarm.isEnabled {
            // A one-time alarm that has rung stays on until its reading is finished.
            if !alarm.repeats, let date = alarm.ringDate, date <= now { continue }
            if updated || !waiting.contains(alarm.id) {
                await save(alarm, now: now)
            } else if let plan = savedPlan(alarm.id) {
                let backups = Self.backups(of: plan, now: now)
                if backups != savedBackups(alarm.id) || !waiting.isSuperset(of: backups.map(\.ringID)) {
                    await setBackups(for: plan, now: now)
                }
            }
        }
        let known = Set(alarms.flatMap { Self.allIDs($0.id) } + [Self.testID])
        for id in waiting.subtracting(known) { system.cancel(id) }
        if problem == nil { store.set(build, forKey: "alarmsSetByBuild") }
    }

    /// Rings in ten seconds so people can hear it before they trust it.
    func ringTest(soundFile: String, now: Date = Date()) async -> Bool {
        if isAllowed != true { await requestAccess() }
        guard isAllowed == true else { return false }
        let plan = RingPlan(ringID: Self.testID, alarmID: Self.testID, title: "Test alarm",
                            when: .once(now.addingTimeInterval(10)), soundFile: soundFile, snoozesLeft: 0)
        return (try? await system.set(plan)) != nil
    }

    // MARK: - When it rings

    /// Reports every change iOS makes to our alarms, such as one starting to ring. Only
    /// works while the app is running, which on a locked iPhone it is not.
    func alarmChanges() -> AsyncStream<Void> { system.changes() }

    /// Called by the lock screen's main button.
    func noteRing(alarmID: String, now: Date = Date()) {
        guard alarmID != Self.testID.uuidString else { return }
        store.set(alarmID, forKey: "ringingAlarm")
        store.set(now, forKey: "ringingSince")
    }

    /// Called by the lock screen's snooze button. Works without opening the app.
    func snooze(alarmID: UUID, ringID: UUID, now: Date = Date()) async throws {
        system.stop(ringID)
        // The button may be on the alarm or on one of its backups. One press covers them all.
        let isFollowUp = ([Self.followUpID(alarmID)] + Self.backupIDs(Self.followUpID(alarmID))).contains(ringID)
        for id in system.soundingIDs().intersection(Self.allIDs(alarmID)) { system.stop(id) }
        cancelFollowUp(alarmID)
        guard var plan = savedPlan(alarmID) else { return }
        markHandled(alarmID, now)
        if !isFollowUp { await setBackups(for: plan, now: now) }     // from tomorrow on
        // The follow-up slot carries the count down; the alarm's own plan is left alone.
        let left = !isFollowUp ? plan.snoozesLeft : store.integer(forKey: "snoozesLeft-\(alarmID)")
        plan.ringID = Self.followUpID(alarmID)
        plan.when = .once(now.addingTimeInterval(Double(Self.snoozeMinutes) * 60))
        plan.snoozesLeft = max(0, left - 1)
        store.set(plan.snoozesLeft, forKey: "snoozesLeft-\(alarmID)")
        try await setFollowUp(plan, now: now)
    }

    /// Call when the app comes to the front.
    func pickUpRing(_ alarms: [Alarm], now: Date = Date()) {
        if let ringing {
            // They came back. If it had not rung yet, that does not use up one of the returns.
            if let due = store.object(forKey: "followUp-\(ringing.id)") as? Date, due > now { returns = max(0, returns - 1) }
            cancelFollowUp(ringing.id)
            return
        }
        // They may have opened the app from its icon while the alarm was still sounding,
        // or after silencing it with the power button.
        let sounding = system.soundingIDs()
        if let alarm = alarms.first(where: { !sounding.isDisjoint(with: Self.allIDs($0.id)) })
            ?? (savedRing(now: now) == nil ? alarms.first(where: { $0.isEnabled && wasSilenced($0.id, now: now) }) : nil) {
            noteRing(alarmID: alarm.id.uuidString, now: now)
        }
        for id in sounding where id != Self.testID { system.stop(id) }
        guard let id = savedRing(now: now), let alarm = alarms.first(where: { $0.id == id }) else { return }
        cancelFollowUp(id)
        cancelBackups(id)     // `checkAll` sets them again for the next day
        returns = 0
        ringing = alarm
    }

    /// Call when the app goes to the background. Rings again if the reading is unfinished.
    func leftApp(now: Date = Date()) async {
        guard let ringing, returns < Self.returnDelays.count, var plan = savedPlan(ringing.id) else { return }
        plan.ringID = Self.followUpID(ringing.id)
        plan.when = .once(now.addingTimeInterval(Self.returnDelays[returns]))
        plan.snoozesLeft = 0
        returns += 1
        do { try await setFollowUp(plan, now: now) } catch { problem = "The reminder to finish your reading could not be set." }
    }

    /// Call when the reading is finished, or when the user chooses to stop for today.
    func finishRing(now: Date = Date()) {
        guard let alarm = ringing else { return }
        cancelFollowUp(alarm.id)
        markHandled(alarm.id, now)
        if !alarm.repeats { alarm.isEnabled = false }
        store.removeObject(forKey: "ringingAlarm")
        store.removeObject(forKey: "ringingSince")
        returns = 0
        ringing = nil
    }

    // MARK: - Helpers

    static let testID = UUID(uuidString: "00000000-0000-0000-0000-0000000000A1")!

    /// Always the same for a given alarm, so it can be found again after a restart.
    static func followUpID(_ id: UUID) -> UUID {
        var bytes = id.uuid
        bytes.0 = ~bytes.0
        return UUID(uuid: bytes)
    }

    /// A backup for a slot: the alarm's own, or its follow-up. `minutes` is 1, 2 or 3.
    static func backupID(_ ringID: UUID, _ minutes: Int) -> UUID {
        var bytes = ringID.uuid
        bytes.1 ^= UInt8(minutes)
        return UUID(uuid: bytes)
    }

    private static func backupIDs(_ ringID: UUID) -> [UUID] { backupMinutes.map { backupID(ringID, $0) } }

    /// Everything that can ring for one alarm.
    private static func allIDs(_ alarmID: UUID) -> [UUID] {
        [alarmID, followUpID(alarmID)].flatMap { [$0] + backupIDs($0) }
    }

    /// The same ring again after one, two and three minutes. For a weekly alarm that has just
    /// rung, today is left out, so it can't ring during or after the reading.
    static func backups(of plan: RingPlan, now: Date, calendar: Calendar = .current) -> [RingPlan] {
        backupMinutes.compactMap { minutes in
            var backup = plan
            backup.ringID = backupID(plan.ringID, minutes)
            let delay = TimeInterval(minutes * 60)
            switch plan.when {
            case .once(let date):
                guard date > now else { return nil }
                backup.when = .once(date.addingTimeInterval(delay))
            case .weekly(let hour, let minute, let days):
                let total = hour * 60 + minute + minutes
                let shift = total / 1440                            // past midnight is the next day
                let justRang = lastRing(of: plan.when, before: now, calendar: calendar)
                    .flatMap { now.timeIntervalSince($0) < delay ? calendar.component(.weekday, from: $0) - 1 : nil }
                let left = days.filter { $0 != justRang }.map { ($0 + shift) % 7 }
                guard !left.isEmpty else { return nil }
                backup.when = .weekly(hour: total % 1440 / 60, minute: total % 60, days: left)
            }
            return backup
        }
    }

    /// The latest time this was due, looking back one week.
    static func lastRing(of when: RingPlan.When, before now: Date, calendar: Calendar = .current) -> Date? {
        switch when {
        case .once(let date):
            return date <= now ? date : nil
        case .weekly(let hour, let minute, let days):
            for offset in 0...7 {
                guard let day = calendar.date(byAdding: .day, value: -offset, to: now),
                      days.contains(calendar.component(.weekday, from: day) - 1),
                      let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day),
                      date <= now else { continue }
                return date
            }
            return nil
        }
    }

    /// A failed backup is not reported: the alarm itself is set, and `checkAll` tries again.
    private func setBackups(for plan: RingPlan, now: Date) async {
        let backups = Self.backups(of: plan, now: now)
        cancelBackups(plan.ringID)
        store.set(try? JSONEncoder().encode(backups), forKey: "backups-\(plan.alarmID)")
        for backup in backups { try? await system.set(backup) }
    }

    private func savedBackups(_ id: UUID) -> [RingPlan]? {
        store.data(forKey: "backups-\(id)").flatMap { try? JSONDecoder().decode([RingPlan].self, from: $0) }
    }

    private func cancelBackups(_ ringID: UUID) {
        for id in Self.backupIDs(ringID) { system.cancel(id) }
    }

    private func setFollowUp(_ plan: RingPlan, now: Date) async throws {
        try await system.set(plan)
        if case .once(let date) = plan.when { store.set(date, forKey: "followUp-\(plan.alarmID)") }
        for backup in Self.backups(of: plan, now: now) { try? await system.set(backup) }
    }

    private func cancelFollowUp(_ id: UUID) {
        system.cancel(Self.followUpID(id))
        cancelBackups(Self.followUpID(id))
        store.removeObject(forKey: "followUp-\(id)")
    }

    /// Rings up to this moment need nothing more.
    private func markHandled(_ id: UUID, _ now: Date) { store.set(now, forKey: Self.handledKey(id)) }

    /// It rang a short while ago, and nobody read, snoozed or changed it since.
    private func wasSilenced(_ id: UUID, now: Date) -> Bool {
        guard let handled = store.object(forKey: Self.handledKey(id)) as? Date, let plan = savedPlan(id) else { return false }
        let rings = [Self.lastRing(of: plan.when, before: now), store.object(forKey: "followUp-\(id)") as? Date]
        return rings.compactMap { $0 }.contains {
            $0 > handled && $0 <= now && now.timeIntervalSince($0) < Self.missedWindow
        }
    }

    private static func handledKey(_ id: UUID) -> String { "handled-\(id)" }
    private static func planKey(_ id: UUID) -> String { "plan-\(id)" }

    private func plan(for alarm: Alarm, next: Date) -> RingPlan {
        RingPlan(ringID: alarm.id, alarmID: alarm.id, title: alarm.title,
                 when: alarm.repeats ? .weekly(hour: alarm.hour24, minute: alarm.minute, days: alarm.repeatDays) : .once(next),
                 soundFile: AlarmTone.find(id: alarm.toneIdentifier).filename + ".caf",
                 snoozesLeft: alarm.maxSnoozes)
    }

    private func remember(_ plan: RingPlan) {
        store.set(try? JSONEncoder().encode(plan), forKey: Self.planKey(plan.alarmID))
    }

    private func savedPlan(_ id: UUID) -> RingPlan? {
        store.data(forKey: Self.planKey(id)).flatMap { try? JSONDecoder().decode(RingPlan.self, from: $0) }
    }

    private func savedRing(now: Date) -> UUID? {
        guard let id = store.string(forKey: "ringingAlarm"),
              let since = store.object(forKey: "ringingSince") as? Date,
              now.timeIntervalSince(since) < Self.ringLifetime else { return nil }
        return UUID(uuidString: id)
    }

    private func isWaiting(_ id: UUID) -> Bool { (try? system.waitingIDs())?.contains(id) ?? false }
}
