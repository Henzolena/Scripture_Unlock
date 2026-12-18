import Foundation
import SwiftData
import Testing
@testable import Scripture_Unlock

/// What version 1.0 (12) saved on people's phones. Used only to prove they can update.
enum Version12 {
    @Model final class Alarm {
        var id: UUID = UUID()
        var label: String = "Morning devotions"
        var hour: Int = 6
        var minute: Int = 0
        var isAM: Bool = true
        var isEnabled: Bool = true
        var repeatDays: [Int] = [1, 2, 3, 4, 5]
        var packId: String = "psalms"
        var translationRaw: String = "ESV"
        var difficultyRaw: String = "Regular"
        var questionCount: Int = 3
        var snoozeCountToday: Int = 0
        var toneIdentifier: String = "alarm_digital_pure"
        var createdAt: Date = Date()
        init() {}
    }
    @Model final class UserProfile {
        var id: UUID = UUID()
        var name: String = ""
        var activePackId: String = "psalms"
        var appearanceRaw: String = "system"
        init() {}
    }
    @Model final class StreakEntry {
        var id: UUID = UUID()
        var date: Date = Date()
        var questionsAnswered: Int = 0
        var questionsCorrect: Int = 0
        var snoozeCount: Int = 0
        var dismissedAt: Date?
        var abandonedAt: Date?
        init() {}
    }
}

@MainActor
struct UpgradeTests {
    @Test func alarmsAndReadingDaysSurviveTheUpdate() throws {
        let url = URL.temporaryDirectory.appending(path: "upgrade-\(UUID()).store")
        do {
            let old = try ModelContainer(for: Schema([Version12.Alarm.self, Version12.UserProfile.self, Version12.StreakEntry.self]),
                                         configurations: ModelConfiguration(url: url))
            let alarm = Version12.Alarm()
            alarm.hour = 9; alarm.minute = 45; alarm.isAM = false; alarm.repeatDays = [0, 6]; alarm.toneIdentifier = "alarm_church_bell"
            let day = Version12.StreakEntry()
            day.dismissedAt = Date()
            old.mainContext.insert(alarm)
            old.mainContext.insert(Version12.UserProfile())
            old.mainContext.insert(day)
            try old.mainContext.save()
        }
        let new = try ModelContainer(for: Schema([Alarm.self, StreakEntry.self, SavedVerse.self, VerseHighlight.self, VerseNote.self]),
                                     configurations: ModelConfiguration(url: url))
        let alarms = try new.mainContext.fetch(FetchDescriptor<Alarm>())
        #expect(alarms.count == 1)
        #expect(alarms.first?.hour24 == 21)
        #expect(alarms.first?.minute == 45)
        #expect(alarms.first?.repeatDays == [0, 6])
        #expect(alarms.first?.toneIdentifier == "alarm_church_bell")
        #expect(alarms.first?.maxSnoozes == 1)
        #expect(try new.mainContext.fetch(FetchDescriptor<StreakEntry>()).first?.dismissedAt != nil)
    }

    /// Build 14 stored alarms, reading days and saved verses. Adding highlights and notes must keep them.
    @Test func savedVersesSurviveAddingHighlightsAndNotes() throws {
        let url = URL.temporaryDirectory.appending(path: "upgrade14-\(UUID()).store")
        do {
            let old = try ModelContainer(for: Schema([Alarm.self, StreakEntry.self, SavedVerse.self]),
                                         configurations: ModelConfiguration(url: url))
            old.mainContext.insert(SavedVerse(book: 43, chapter: 3, verse: 16))
            old.mainContext.insert(StreakEntry())
            try old.mainContext.save()
        }
        let new = try ModelContainer(for: Schema([Alarm.self, StreakEntry.self, SavedVerse.self, VerseHighlight.self, VerseNote.self]),
                                     configurations: ModelConfiguration(url: url))
        let saved = try new.mainContext.fetch(FetchDescriptor<SavedVerse>())
        #expect(saved.map { [$0.book, $0.chapter, $0.verse] } == [[43, 3, 16]])
        #expect(try new.mainContext.fetch(FetchDescriptor<StreakEntry>()).count == 1)
        new.mainContext.insert(VerseHighlight(book: 43, chapter: 3, verse: 16, color: .green))
        new.mainContext.insert(VerseNote(book: 43, chapter: 3, verses: [17, 16], text: "Love first"))
        try new.mainContext.save()
        #expect(try new.mainContext.fetch(FetchDescriptor<VerseHighlight>()).first?.color == .green)
        #expect(try new.mainContext.fetch(FetchDescriptor<VerseNote>()).first?.verses == [16, 17])
    }

    @Test func readingTwiceInADayCountsOnce() throws {
        let container = try ModelContainer(for: StreakEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        StreakEntry.markRead(attempts: 2, correct: 2, in: container.mainContext)
        StreakEntry.markRead(attempts: 3, correct: 2, in: container.mainContext)
        let entries = try container.mainContext.fetch(FetchDescriptor<StreakEntry>())
        #expect(entries.count == 1)
        #expect(entries.first?.questionsAnswered == 5)
    }
}
