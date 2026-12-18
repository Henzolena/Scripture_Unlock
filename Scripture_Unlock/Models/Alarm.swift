import Foundation
import SwiftData

/// An alarm the user made. Stored on the phone only.
///
/// `hour` is 0-11 with `isAM`, which is how earlier versions stored it. Use `hour24`.
@Model
final class Alarm {
    var id: UUID = UUID()
    var label: String = ""
    var hour: Int = 6
    var minute: Int = 0
    var isAM: Bool = true
    var isEnabled: Bool = true
    /// 0 = Sunday ... 6 = Saturday. Empty means it rings once.
    var repeatDays: [Int] = [1, 2, 3, 4, 5]
    /// How many questions to answer, 1 to 3.
    var questionCount: Int = 2
    /// How many times it can be snoozed each time it rings. 0 means no snooze.
    var maxSnoozes: Int = 1
    var toneIdentifier: String = AlarmTone.all[0].id
    /// When a one-time alarm is due. Lets us tell "waiting" from "already rang".
    var ringDate: Date?
    var createdAt: Date = Date()

    init(hour24: Int = 6, minute: Int = 0, repeatDays: [Int] = [1, 2, 3, 4, 5]) {
        self.id = UUID()
        self.minute = minute
        self.repeatDays = repeatDays
        self.hour24 = hour24
    }

    var hour24: Int {
        get { isAM ? hour : hour + 12 }
        set { isAM = newValue < 12; hour = newValue % 12 }
    }

    var repeats: Bool { !repeatDays.isEmpty }
    var title: String { label.isEmpty ? "Morning reading" : label }
    var questions: Int { min(max(questionCount, 1), 3) }

    /// The next time this alarm's clock time comes round, whether or not it is on.
    ///
    /// Looks eight days ahead, not seven: an alarm for one weekday that has already
    /// rung today is next due on the same weekday next week.
    func nextTime(after now: Date = Date(), calendar: Calendar = .current) -> Date? {
        for offset in 0...7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: now) else { continue }
            let weekday = calendar.component(.weekday, from: day) - 1
            if repeats && !repeatDays.contains(weekday) { continue }
            if let date = calendar.date(bySettingHour: hour24, minute: minute, second: 0, of: day), date > now {
                return date
            }
        }
        return nil
    }

    /// The next time it will really ring, or nil if it is off or finished.
    func nextRing(after now: Date = Date()) -> Date? {
        guard isEnabled else { return nil }
        if repeats { return nextTime(after: now) }
        guard let ringDate else { return nextTime(after: now) }
        return ringDate > now ? ringDate : nil
    }

    var daysText: String {
        switch Set(repeatDays) {
        case []: return "Once"
        case Set(0...6): return "Every day"
        case Set(1...5): return "Weekdays"
        case [0, 6]: return "Weekends"
        default:
            let names = Calendar.current.shortWeekdaySymbols
            return repeatDays.sorted().map { names[$0] }.joined(separator: ", ")
        }
    }
}
