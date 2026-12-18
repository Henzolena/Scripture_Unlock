import Foundation
import Testing
@testable import Scripture_Unlock

@MainActor
struct ReadingPlanTests {
    private func freshDefaults() -> UserDefaults {
        let name = "plan-tests-\(UUID())"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private let day = 86_400.0

    @Test(arguments: [(ReadingPlan.bibleChapterADay, 1_189), (.newTestament, 260), (.gospels, 89), (.psalmsAndProverbs, 181)])
    func aChapterADayCoversEveryChapterOnce(plan: ReadingPlan, days: Int) {
        #expect(plan.dayCount == days)
        #expect(plan.days.allSatisfy { $0.count == 1 })
        #expect(Set(plan.days.flatMap { $0 }).count == days)
    }

    @Test func theYearPlanReadsTheWholeBibleInOrder() {
        let days = ReadingPlan.bibleInAYear.days
        #expect(days.count == 365)
        #expect(days.allSatisfy { (3...4).contains($0.count) })
        let all = days.flatMap { $0 }
        #expect(all.count == 1_189)
        #expect(all.first == Reading.Part(book: 1, chapter: 1))
        #expect(all.last == Reading.Part(book: 66, chapter: 22))
        #expect(zip(all, all.dropFirst()).allSatisfy { ($0.book, $0.chapter) < ($1.book, $1.chapter) })
    }

    @Test func aDayReadStaysTodayUntilTomorrowThenMovesOn() {
        let defaults = freshDefaults()
        let plan = ReadingPlan.gospels
        let now = Date()
        #expect(plan.today(now: now, defaults: defaults)?.title == "Matthew 1")
        plan.markRead(day: 0, now: now, defaults: defaults)
        #expect(plan.today(now: now, defaults: defaults)?.title == "Matthew 1")       // "Read again"
        plan.markRead(day: 0, now: now, defaults: defaults)                            // reading it twice
        #expect(plan.daysRead(defaults: defaults) == 1)
        #expect(plan.today(now: now.addingTimeInterval(day), defaults: defaults)?.title == "Matthew 2")
        // A missed day waits: three days later it is still chapter 2.
        #expect(plan.today(now: now.addingTimeInterval(3 * day), defaults: defaults)?.title == "Matthew 2")
        plan.startOver(defaults: defaults)
        #expect(plan.today(now: now, defaults: defaults)?.title == "Matthew 1")
    }

    @Test func aFinishedPlanStartsAgain() {
        let defaults = freshDefaults()
        let plan = ReadingPlan.gospels
        var now = Date()
        for index in 0..<plan.dayCount {
            #expect(plan.todayIndex(now: now, defaults: defaults) == index)
            plan.markRead(day: index, now: now, defaults: defaults)
            now += day
        }
        #expect(plan.today(now: now, defaults: defaults)?.title == "Matthew 1")
    }

    @Test func yearPlanDaysAreNamedByTheirChapters() {
        let defaults = freshDefaults()
        let first = ReadingPlan.bibleInAYear.today(defaults: defaults)
        #expect(first?.title == "Genesis 1-3")
        #expect(first?.detail == "Day 1 of 365")
        #expect(first?.sections(in: .bsb).count == 3)
        #expect(Bible.shared.reference(chapters: [.init(book: 1, chapter: 50), .init(book: 2, chapter: 1), .init(book: 2, chapter: 2)])
                == "Genesis 50; Exodus 1-2")
    }

    @Test func favouritesFollowTheDate() {
        let defaults = freshDefaults()
        #expect(ReadingPlan.current(defaults) == .favourites)
        #expect(TodayReading.current(defaults: defaults)?.id == PassageLibrary.forDay()?.id)
        defaults.set(ReadingPlan.newTestament.rawValue, forKey: ReadingPlan.storageKey)
        #expect(TodayReading.current(defaults: defaults)?.title == "Matthew 1")
    }
}

@MainActor
struct MissingWordTests {
    /// Every chapter of the Bible, in every translation, gives fair questions.
    @Test(arguments: Bible.Translation.allCases)
    func everyChapterGivesFairQuestions(translation: Bible.Translation) {
        var generator = SeededGenerator(seed: 7)
        for book in Bible.shared.books {
            for chapter in 1...book.chapters {
                let verses = Bible.shared.verses(book: book.number, chapter: chapter, in: translation)
                let questions = MissingWord.questions(from: verses, count: 3, using: &generator)
                #expect(!questions.isEmpty, "\(book.name) \(chapter) \(translation)")
                if verses.count(where: { $0.text.count >= 30 }) >= 3 {
                    #expect(questions.count == 3, "\(book.name) \(chapter) \(translation)")
                }
                for question in questions {
                    let verse = verses.first { $0.number == question.verse }!
                    let choices = question.wrong + [question.answer]
                    #expect(Set(choices.map { $0.lowercased() }).count == 4, "\(book.name) \(chapter):\(question.verse)")
                    #expect(question.quote!.contains(MissingWord.blank))
                    #expect(question.book == book.number && question.chapter == chapter)
                    // Putting the answer back gives the verse.
                    #expect(question.quote!.replacingOccurrences(of: MissingWord.blank, with: question.answer) == verse.text)
                    // No wrong choice also appears in the verse, so only one choice fits.
                    let words = Set(verse.text.lowercased().split { !$0.isLetter }.map(String.init))
                    #expect(question.wrong.allSatisfy { !words.contains($0.lowercased()) }, "\(book.name) \(chapter):\(question.verse)")
                }
            }
        }
    }

    @Test func aPlanDayIsAskedThroughTheUsualRound() {
        let verses = Bible.shared.verses(book: 43, chapter: 3, in: .web)
        let round = QuestionRound(questions: MissingWord.questions(from: verses, count: 2), count: 2)
        #expect(round.total == 2)
        while let asked = round.current { round.answer(asked.question.answer) }
        #expect(round.isFinished)
    }
}

/// Repeatable randomness, so a failing chapter fails every time.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE5_E9B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
