import AVFoundation
import Foundation
import Testing
@testable import Scripture_Unlock

/// Stands in for iOS so the alarm rules can be tested without a phone.
@MainActor
final class FakeAlarmSystem: AlarmSystem {
    var isAllowed: Bool? = true
    var refuses = false
    var plans: [UUID: RingPlan] = [:]
    var sets: [UUID] = []
    struct Refused: Error {}

    func requestAccess() async -> Bool { isAllowed ?? false }
    func set(_ plan: RingPlan) async throws {
        if refuses { throw Refused() }
        sets.append(plan.ringID)
        plans[plan.ringID] = plan
    }
    func cancel(_ ringID: UUID) { plans[ringID] = nil }
    func stop(_ ringID: UUID) { if case .once = plans[ringID]?.when { plans[ringID] = nil } }
    func waitingIDs() throws -> Set<UUID> { Set(plans.keys) }
    var sounding: Set<UUID> = []
    func soundingIDs() -> Set<UUID> { sounding }
    func changes() -> AsyncStream<Void> { AsyncStream { $0.finish() } }
}

@MainActor
struct AlarmCenterTests {
    let system = FakeAlarmSystem()
    let store: UserDefaults
    let center: AlarmCenter

    init() {
        store = UserDefaults(suiteName: "test-\(UUID())")!
        center = AlarmCenter(system: system, store: store)
    }

    private func date(_ text: String) -> Date {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd HH:mm"
        return format.date(from: text)!
    }

    // 2026-12-16 is a Wednesday (3).

    @Test func onceAWeekAlarmIsDueNextWeekAfterItRings() {
        let alarm = Alarm(hour24: 6, repeatDays: [3])
        #expect(alarm.nextRing(after: date("2026-12-16 06:01")) == date("2026-12-23 06:00"))
        #expect(alarm.nextRing(after: date("2026-12-16 05:59")) == date("2026-12-16 06:00"))
    }

    @Test func noonAndMidnightAreNotMixedUp() {
        #expect(Alarm(hour24: 0).hour24 == 0)
        #expect(Alarm(hour24: 12).hour24 == 12)
        #expect(Alarm(hour24: 0, repeatDays: []).nextTime(after: date("2026-12-16 10:00")) == date("2026-12-17 00:00"))
        #expect(Alarm(hour24: 12, repeatDays: []).nextTime(after: date("2026-12-16 10:00")) == date("2026-12-16 12:00"))
    }

    @Test func snoozeRingsForRealAndKeepsTheWeeklyAlarm() async throws {
        let alarm = Alarm(repeatDays: [3])
        await center.save(alarm)
        let weekly = system.plans[alarm.id]
        let now = date("2026-12-16 06:00")
        try await center.snooze(alarmID: alarm.id, ringID: alarm.id, now: now)
        #expect(system.plans[alarm.id] == weekly)
        #expect(system.plans[AlarmCenter.followUpID(alarm.id)]?.when == .once(now.addingTimeInterval(300)))
    }

    @Test func snoozeStopsBeingOfferedAtTheLimit() async throws {
        let alarm = Alarm()
        alarm.maxSnoozes = 2
        await center.save(alarm)
        let follow = AlarmCenter.followUpID(alarm.id)
        try await center.snooze(alarmID: alarm.id, ringID: alarm.id)
        #expect(system.plans[follow]?.snoozesLeft == 1)
        try await center.snooze(alarmID: alarm.id, ringID: follow)
        #expect(system.plans[follow]?.snoozesLeft == 0)
        // The next morning starts with both snoozes again.
        try await center.snooze(alarmID: alarm.id, ringID: alarm.id)
        #expect(system.plans[follow]?.snoozesLeft == 1)
    }

    @Test func leavingRingsAgainAndFinishingClearsIt() async {
        let alarm = Alarm()
        await center.save(alarm)
        center.noteRing(alarmID: alarm.id.uuidString)
        center.pickUpRing([alarm])
        #expect(center.ringing === alarm)
        let follow = AlarmCenter.followUpID(alarm.id)
        await center.leftApp()
        #expect(system.plans[follow] != nil)
        center.pickUpRing([alarm])
        #expect(system.plans[follow] == nil, "coming back cancels the reminder")
        await center.leftApp()
        center.finishRing()
        #expect(system.plans[follow] == nil)
        #expect(system.plans[alarm.id] != nil, "the weekly alarm is still set")
        #expect(center.ringing == nil)
    }

    @Test func openingFromTheIconWhileItRingsStartsTheReading() async throws {
        let alarm = Alarm(), other = Alarm()
        await center.save(alarm)
        await center.save(other)
        system.sounding = [alarm.id]
        center.pickUpRing([other, alarm])
        #expect(center.ringing === alarm)
        #expect(system.plans[alarm.id] != nil, "the weekly alarm is still set")
        center.finishRing()
        // The same when it is the snooze that is ringing.
        try await center.snooze(alarmID: other.id, ringID: other.id)
        system.sounding = [AlarmCenter.followUpID(other.id)]
        center.pickUpRing([other, alarm])
        #expect(center.ringing === other)
    }

    // MARK: The power button silences an alarm without telling the app

    private func backup(_ id: UUID, _ minutes: Int) -> RingPlan.When? {
        system.plans[AlarmCenter.backupID(id, minutes)]?.when
    }

    @Test func everyAlarmRingsAgainAfterOneTwoAndThreeMinutes() async {
        let alarm = Alarm(hour24: 6, repeatDays: [1, 3]), once = Alarm(hour24: 6, repeatDays: [])
        let late = Alarm(hour24: 23, minute: 59, repeatDays: [3, 6])
        for each in [alarm, once, late] { await center.save(each, now: date("2026-12-16 05:00")) }
        for minutes in 1...3 {
            #expect(backup(alarm.id, minutes) == .weekly(hour: 6, minute: minutes, days: [1, 3]))
            #expect(backup(once.id, minutes) == .once(date("2026-12-16 06:0\(minutes)")))
            #expect(backup(late.id, minutes) == .weekly(hour: 0, minute: minutes - 1, days: [4, 0]), "past midnight is the next day")
        }
        #expect(system.plans.count == 12, "no two share a slot")
    }

    @Test func openingAfterThePowerButtonStartsTheReading() async {
        let alarm = Alarm(hour24: 6, repeatDays: [3])
        await center.save(alarm, now: date("2026-12-16 05:00"))
        center.pickUpRing([alarm], now: date("2026-12-16 05:30"))
        #expect(center.ringing == nil, "it has not rung yet")
        center.pickUpRing([alarm], now: date("2026-12-16 06:01"))
        #expect(center.ringing === alarm)
        center.finishRing(now: date("2026-12-16 06:04"))
        center.pickUpRing([alarm], now: date("2026-12-16 06:05"))
        #expect(center.ringing == nil, "a finished reading is not asked for again")
    }

    @Test func openingMuchLaterDoesNotStartTheAlarm() async {
        let alarm = Alarm(hour24: 6, repeatDays: [3])
        await center.save(alarm, now: date("2026-12-16 05:00"))
        center.pickUpRing([alarm], now: date("2026-12-16 06:20"))
        #expect(center.ringing == nil)
    }

    @Test func newAlarmForATimeJustPassedIsNotARing() async {
        let alarm = Alarm(hour24: 6, repeatDays: [3])
        await center.save(alarm, now: date("2026-12-16 06:03"))
        center.pickUpRing([alarm], now: date("2026-12-16 06:04"))
        #expect(center.ringing == nil)
    }

    @Test func readingStopsTodaysBackupAndKeepsTheOtherDays() async {
        let alarm = Alarm(hour24: 6, repeatDays: [1, 3])
        await center.save(alarm, now: date("2026-12-16 05:00"))
        center.noteRing(alarmID: alarm.id.uuidString, now: date("2026-12-16 06:00"))
        center.pickUpRing([alarm], now: date("2026-12-16 06:00"))
        for minutes in 1...3 { #expect(backup(alarm.id, minutes) == nil) }
        await center.checkAll([alarm], build: "1", now: date("2026-12-16 06:00"))
        for minutes in 1...3 {
            #expect(backup(alarm.id, minutes) == .weekly(hour: 6, minute: minutes, days: [1]), "not today")
        }
        center.finishRing(now: date("2026-12-16 06:01"))
        await center.checkAll([alarm], build: "1", now: date("2026-12-16 12:00"))
        for minutes in 1...3 {
            #expect(backup(alarm.id, minutes) == .weekly(hour: 6, minute: minutes, days: [1, 3]))
        }
    }

    @Test func snoozingABackupCountsAsSnoozingTheAlarm() async throws {
        let alarm = Alarm(hour24: 6, repeatDays: [1, 3]), follow = AlarmCenter.followUpID(alarm.id)
        await center.save(alarm, now: date("2026-12-16 05:00"))
        try await center.snooze(alarmID: alarm.id, ringID: AlarmCenter.backupID(alarm.id, 1), now: date("2026-12-16 06:01"))
        #expect(system.plans[follow]?.when == .once(date("2026-12-16 06:06")))
        #expect(system.plans[follow]?.snoozesLeft == 0)
        #expect(backup(alarm.id, 2) == .weekly(hour: 6, minute: 2, days: [1]))
        #expect(backup(alarm.id, 3) == .weekly(hour: 6, minute: 3, days: [1]))
    }

    @Test func snoozeMovesTheBackups() async throws {
        let alarm = Alarm(hour24: 6, repeatDays: [1, 3]), follow = AlarmCenter.followUpID(alarm.id)
        await center.save(alarm, now: date("2026-12-16 05:00"))
        try await center.snooze(alarmID: alarm.id, ringID: alarm.id, now: date("2026-12-16 06:00"))
        for minutes in 1...3 {
            #expect(backup(alarm.id, minutes) == .weekly(hour: 6, minute: minutes, days: [1]), "not during the snooze")
            #expect(backup(follow, minutes) == .once(date("2026-12-16 06:0\(5 + minutes)")))
        }
        center.pickUpRing([alarm], now: date("2026-12-16 06:03"))
        #expect(center.ringing == nil, "opening the app during a snooze leaves it alone")
        center.pickUpRing([alarm], now: date("2026-12-16 06:06"))
        #expect(center.ringing === alarm, "the snooze was silenced")
        #expect(backup(follow, 1) == nil)
    }

    @Test func testAlarmNeverStartsAReading() {
        system.sounding = [AlarmCenter.testID]
        center.pickUpRing([Alarm()])
        #expect(center.ringing == nil)
    }

    @Test func leavingOverAndOverEventuallyStops() async {
        let alarm = Alarm()
        await center.save(alarm)
        center.noteRing(alarmID: alarm.id.uuidString)
        center.pickUpRing([alarm])
        var now = Date()
        for _ in 0..<10 {
            await center.leftApp(now: now)
            now += 200     // long enough for each return to ring
            center.pickUpRing([alarm], now: now)
        }
        #expect(system.sets.filter { $0 == AlarmCenter.followUpID(alarm.id) }.count == AlarmCenter.returnDelays.count)
    }

    @Test func comingBackBeforeItRingsDoesNotUseUpAReturn() async {
        let alarm = Alarm()
        await center.save(alarm)
        center.noteRing(alarmID: alarm.id.uuidString)
        center.pickUpRing([alarm])
        var now = Date()
        for _ in 0..<5 {
            await center.leftApp(now: now)
            now += 5
            center.pickUpRing([alarm], now: now)
            center.pickUpRing([alarm], now: now)     // the app can call this twice on the way back
        }
        await center.leftApp(now: now)
        #expect(system.plans[AlarmCenter.followUpID(alarm.id)]?.when == .once(now + AlarmCenter.returnDelays[0]))
    }

    @Test func oneTimeAlarmFinishes() async {
        let alarm = Alarm(hour24: 6, repeatDays: [])
        await center.save(alarm, now: date("2026-12-16 05:00"))
        #expect(alarm.ringDate == date("2026-12-16 06:00"))
        center.noteRing(alarmID: alarm.id.uuidString)
        center.pickUpRing([alarm])
        center.finishRing()
        #expect(!alarm.isEnabled)
    }

    @Test func oneTimeAlarmThatWasNeverOpenedIsTurnedOff() async {
        let alarm = Alarm(hour24: 6, repeatDays: [])
        await center.save(alarm, now: date("2026-12-16 05:00"))
        system.plans = [:]
        await center.checkAll([alarm], build: "1", now: date("2026-12-16 09:00"))
        #expect(!alarm.isEnabled)
        #expect(system.plans.isEmpty)
    }

    @Test func snoozedOneTimeAlarmStaysOnUntilRead() async throws {
        let alarm = Alarm(hour24: 6, repeatDays: [])
        await center.save(alarm, now: date("2026-12-16 05:00"))
        try await center.snooze(alarmID: alarm.id, ringID: alarm.id, now: date("2026-12-16 06:00"))
        await center.checkAll([alarm], build: "1", now: date("2026-12-16 06:02"))
        #expect(alarm.isEnabled)
        #expect(system.plans[AlarmCenter.followUpID(alarm.id)] != nil)
    }

    @Test func lostAlarmsAreSetAgainAndWorkingOnesAreLeftAlone() async {
        let kept = Alarm(), lost = Alarm()
        func count(_ alarm: Alarm) -> Int { system.sets.filter { $0 == alarm.id }.count }
        await center.checkAll([kept, lost], build: "1")
        #expect(count(kept) == 1 && count(lost) == 1)
        system.plans[lost.id] = nil
        await center.checkAll([kept, lost], build: "1")
        #expect(count(kept) == 1 && count(lost) == 2)
        await center.checkAll([kept, lost], build: "2")
        #expect(count(kept) == 2 && count(lost) == 3, "an update sets every alarm again once")
    }

    @Test func leftoverAlarmsAreRemoved() async {
        let alarm = Alarm()
        await center.save(alarm)
        center.remove(alarm)
        #expect(system.plans.isEmpty)
        system.plans[UUID()] = RingPlan(ringID: UUID(), alarmID: UUID(), title: "", when: .once(Date()), soundFile: "", snoozesLeft: 0)
        await center.checkAll([], build: "1")
        #expect(system.plans.isEmpty)
    }

    @Test func switchedOffAlarmNeverRings() async {
        let alarm = Alarm()
        await center.save(alarm)
        alarm.isEnabled = false
        await center.save(alarm)
        #expect(system.plans.isEmpty)
        #expect(alarm.nextRing() == nil)
    }

    @Test func failuresAreShown() async {
        system.refuses = true
        #expect(await center.save(Alarm()) == false)
        #expect(center.problem != nil)
        system.refuses = false
        #expect(await center.save(Alarm()))
        #expect(center.problem == nil)
    }

    @Test func refusedPermissionIsReported() async {
        system.isAllowed = false
        await center.checkAll([Alarm()], build: "1")
        #expect(center.isAllowed == false)
        #expect(await center.save(Alarm()) == false)
    }

    @Test func oldRingIsForgotten() {
        let alarm = Alarm()
        center.noteRing(alarmID: alarm.id.uuidString, now: date("2026-12-16 06:00"))
        center.pickUpRing([alarm], now: date("2026-12-16 18:00"))
        #expect(center.ringing == nil)
    }

    /// iOS swaps in its default sound for anything of 30 seconds or more.
    @Test func everySoundIsInTheAppAndShortEnoughForIOS() {
        for tone in AlarmTone.all {
            let url = Bundle.main.url(forResource: tone.filename, withExtension: "caf")
            let seconds = url.flatMap { try? AVAudioPlayer(contentsOf: $0).duration } ?? 0
            #expect(seconds > 0 && seconds < 30, "\(tone.filename) is \(seconds) seconds")
        }
    }
}
