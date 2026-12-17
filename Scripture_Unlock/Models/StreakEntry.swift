import Foundation
import SwiftData

/// One row per day. The name is kept from earlier versions so saved days survive updates.
@Model
final class StreakEntry {
    var id: UUID = UUID()
    var date: Date = Calendar.current.startOfDay(for: Date())
    var questionsAnswered: Int = 0
    var questionsCorrect: Int = 0
    /// When the day's reading was finished. Nil means it was not.
    var dismissedAt: Date?

    init(date: Date = Date()) {
        self.date = Calendar.current.startOfDay(for: date)
    }

    /// Marks today as read. Reading twice in a day is still one day.
    static func markRead(attempts: Int, correct: Int, in context: ModelContext, now: Date = Date()) {
        let day = Calendar.current.startOfDay(for: now)
        let all = (try? context.fetch(FetchDescriptor<StreakEntry>())) ?? []
        let entry = all.first { Calendar.current.isDate($0.date, inSameDayAs: day) } ?? {
            let new = StreakEntry(date: day)
            context.insert(new)
            return new
        }()
        entry.questionsAnswered += attempts
        entry.questionsCorrect += correct
        entry.dismissedAt = entry.dismissedAt ?? now
        try? context.save()
    }
}

/// Counts days read in a row. One missed day a week is a rest day and does not end the streak.
enum Streak {
    static func count(readDays: [Date], today: Date = Date(), calendar: Calendar = .current) -> Int {
        let days = Set(readDays.map { calendar.startOfDay(for: $0) })
        guard let first = days.min() else { return 0 }
        var day = calendar.startOfDay(for: today)
        var count = 0
        var lastRest: Date?
        // Today is still open, so not having read yet is not a miss.
        if !days.contains(day) { day = calendar.date(byAdding: .day, value: -1, to: day)! }
        while day >= first {
            if days.contains(day) {
                count += 1
            } else {
                if let lastRest, calendar.dateComponents([.day], from: day, to: lastRest).day! < 7 { break }
                lastRest = day
            }
            day = calendar.date(byAdding: .day, value: -1, to: day)!
        }
        return count
    }
}
