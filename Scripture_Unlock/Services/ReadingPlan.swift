import Foundation

/// What the daily reading is. "Favourite passages" is the 30 hand-picked readings with written
/// questions; the others go through whole books, chapter by chapter, and remember where you are.
enum ReadingPlan: String, CaseIterable, Identifiable {
    case favourites, bibleInAYear, bibleChapterADay, newTestament, gospels, psalmsAndProverbs

    /// Where the choice is kept. Views read it with `@AppStorage(ReadingPlan.storageKey)`.
    static let storageKey = "readingPlan"
    static let standard = ReadingPlan.favourites

    static func current(_ defaults: UserDefaults = .standard) -> ReadingPlan {
        defaults.string(forKey: storageKey).flatMap(ReadingPlan.init) ?? standard
    }

    var id: String { rawValue }

    var name: String {
        switch self {
        case .favourites: "Favourite passages"
        case .bibleInAYear: "The whole Bible in a year"
        case .bibleChapterADay: "The whole Bible, a chapter a day"
        case .newTestament: "The New Testament"
        case .gospels: "The four Gospels"
        case .psalmsAndProverbs: "Psalms and Proverbs"
        }
    }

    var summary: String {
        switch self {
        case .favourites: "30 well-loved passages, each with its own questions."
        case .bibleInAYear: "Genesis to Revelation, 3 or 4 chapters a day, \(dayCount.formatted()) days."
        default: "A chapter a day, \(dayCount.formatted()) days."
        }
    }

    // MARK: - Days

    /// Each day's chapters. Empty for favourites, which follow the date instead.
    var days: [[Reading.Part]] { Self.cache[self] ?? [] }

    var dayCount: Int { self == .favourites ? PassageLibrary.all.count : days.count }

    private static let cache: [ReadingPlan: [[Reading.Part]]] = {
        let books = Bible.shared.books
        func chapters(_ range: ClosedRange<Int>) -> [Reading.Part] {
            books.filter { range.contains($0.number) }
                .flatMap { book in (1...book.chapters).map { Reading.Part(book: book.number, chapter: $0) } }
        }
        let all = chapters(1...66)
        // 1,189 chapters over 365 days: each day gets 3 or 4.
        let year = (0..<365).map { day in Array(all[(day * all.count / 365)..<((day + 1) * all.count / 365)]) }
        return [
            .bibleInAYear: year,
            .bibleChapterADay: all.map { [$0] },
            .newTestament: chapters(40...66).map { [$0] },
            .gospels: chapters(40...43).map { [$0] },
            .psalmsAndProverbs: chapters(19...20).map { [$0] },
        ]
    }()

    // MARK: - Progress

    /// Today's reading in this plan.
    func today(now: Date = Date(), defaults: UserDefaults = .standard) -> Reading? {
        if self == .favourites { return PassageLibrary.forDay(now).map { Reading(passage: $0) } }
        let day = todayIndex(now: now, defaults: defaults)
        return days.indices.contains(day) ? Reading(plan: self, day: day, parts: days[day], dayCount: dayCount) : nil
    }

    /// The next day not yet read. A day finished today stays today's reading until tomorrow,
    /// so the alarm and "Read again" show the same chapters.
    func todayIndex(now: Date = Date(), defaults: UserDefaults = .standard) -> Int {
        let next = defaults.integer(forKey: key("next"))
        let doneToday = defaults.string(forKey: key("doneOn")) == Self.dayString(now)
        let day = doneToday ? next - 1 : next
        return days.isEmpty ? 0 : (day % days.count + days.count) % days.count
    }

    /// Days finished so far, for "12 of 365 days read". Starts again from 0 after the last day.
    func daysRead(defaults: UserDefaults = .standard) -> Int { defaults.integer(forKey: key("next")) }

    /// Moves the plan on once `day` has been read. After the last day it starts again.
    func markRead(day: Int, now: Date = Date(), defaults: UserDefaults = .standard) {
        guard !days.isEmpty, day == defaults.integer(forKey: key("next")) % days.count else { return }
        defaults.set(day + 1 >= days.count ? 0 : day + 1, forKey: key("next"))
        defaults.set(Self.dayString(now), forKey: key("doneOn"))
    }

    func startOver(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key("next"))
        defaults.removeObject(forKey: key("doneOn"))
    }

    private func key(_ name: String) -> String { "plan.\(rawValue).\(name)" }

    private static func dayString(_ date: Date) -> String {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return "\(parts.year!)-\(parts.month!)-\(parts.day!)"
    }
}

/// The reading the alarm and the Today screen open.
enum TodayReading {
    static func current(now: Date = Date(), defaults: UserDefaults = .standard) -> Reading? {
        ReadingPlan.current(defaults).today(now: now, defaults: defaults)
    }
}
