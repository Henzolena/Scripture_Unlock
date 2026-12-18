import Foundation
import Testing
@testable import Scripture_Unlock

@MainActor
struct ContentTests {
    /// The BSB leaves 16 disputed verses out (Matthew 17:21 and others), as most modern Bibles do.
    /// The WEB leaves out 5 (Luke 17:36 and others) and puts Romans 16:25-27 at 14:24-26.
    @Test(arguments: [(Bible.Translation.kjv, 31_102), (.bsb, 31_086), (.web, 31_098)])
    func wholeBibleIsInTheApp(translation: Bible.Translation, verses: Int) {
        #expect(Bible.shared.books.count == 66)
        let total = Bible.shared.books.reduce(0) { sum, book in
            sum + (1...book.chapters).reduce(0) { $0 + Bible.shared.verses(book: book.number, chapter: $1, in: translation).count }
        }
        #expect(total == verses)
    }

    @Test func bsbIsTheDefault() {
        #expect(Bible.Translation.standard == .bsb)
        #expect(Bible.Translation.bsb.name == "Berean Standard Bible")
        #expect(Bible.Translation.kjv.shortName == "KJV")
        #expect(Bible.Translation.allCases == [.bsb, .web, .kjv])
        #expect(Bible.Translation.web.name == "World English Bible")
    }

    /// An alarm once showed no verses because the file was replaced while the app was open.
    @Test func bibleKeepsWorkingIfItsFileIsRemoved() throws {
        let copy = URL.temporaryDirectory.appending(path: "bible-\(UUID()).sqlite")
        try FileManager.default.copyItem(at: #require(Bundle.main.url(forResource: "bible", withExtension: "sqlite")), to: copy)
        let bible = Bible(file: copy)
        try FileManager.default.removeItem(at: copy)
        #expect(bible.verses(book: 49, chapter: 6, from: 10, to: 17, in: .bsb).count == 8)
    }

    @Test func knownVersesAreInTheRightPlace() {
        func text(_ b: Int, _ c: Int, _ v: Int, _ t: Bible.Translation = .kjv) -> String {
            Bible.shared.verses(book: b, chapter: c, from: v, to: v, in: t).first?.text ?? ""
        }
        #expect(text(43, 3, 16, .bsb).hasPrefix("For God so loved the world that He gave His one and only Son"))
        #expect(text(19, 23, 1, .bsb).contains("The LORD is my shepherd"))
        #expect(text(66, 22, 21, .bsb).hasPrefix("The grace of the Lord Jesus"))
        #expect(text(40, 17, 21, .bsb).isEmpty)
        #expect(text(43, 3, 16, .web).hasPrefix("For God so loved the world, that he gave his only born Son"))
        #expect(text(19, 23, 1, .web).contains("Yahweh is my shepherd"))
        #expect(text(42, 17, 36, .web).isEmpty)
        #expect(!text(45, 14, 25, .web).isEmpty)
        #expect(text(43, 3, 16).hasPrefix("For God so loved the world"))
        #expect(text(40, 2, 16).hasPrefix("Then Herod"))
        #expect(text(41, 4, 40).contains("Why are ye so fearful?"))
        #expect(text(66, 22, 21).hasPrefix("The grace of our Lord Jesus Christ"))
        #expect(text(19, 23, 1).contains("The LORD is my shepherd"))
    }

    @Test func everyAnswerIsProvenByItsVerse() {
        #expect(PassageLibrary.all.count == 30)
        for passage in PassageLibrary.all {
            let bsb = Bible.shared.verses(of: passage, in: .bsb)
            let kjv = Bible.shared.verses(of: passage, in: .kjv)
            #expect(bsb.count == passage.lastVerse - passage.firstVerse + 1)
            #expect(kjv.count == bsb.count)
            #expect(passage.questions.count == 3)
            for question in passage.questions {
                #expect(bsb.first { $0.number == question.verse }?.text.contains(question.proof) == true, "\(question.prompt)")
                #expect(kjv.first { $0.number == question.verse }?.text.contains(question.kjvProof) == true, "\(question.prompt)")
                #expect(Set(question.wrong + [question.answer]).count == 4)
            }
        }
    }

    @Test func dailyReadingChangesEachDayAndNeverRunsOut() {
        let start = Date()
        let ids = (0..<60).compactMap { PassageLibrary.forDay(start.addingTimeInterval(Double($0) * 86_400))?.id }
        #expect(ids.count == 60)
        #expect(ids[0] != ids[1])
        #expect(Set(ids).count == 30)
        #expect(PassageLibrary.forDay(Date(timeIntervalSince1970: 0)) != nil)
    }

    @Test func searchFindsVersesAndIgnoresSymbols() {
        #expect(Bible.shared.search("loved the world", in: .bsb).contains { $0.book == 43 && $0.chapter == 3 && $0.number == 16 })
        #expect(Bible.shared.search("loved the world", in: .kjv).contains { $0.book == 43 && $0.chapter == 3 && $0.number == 16 })
        #expect(Bible.shared.search("%%%").isEmpty)
        #expect(Bible.shared.search("'; drop table verse").isEmpty)
        #expect(Bible.shared.search("ab").isEmpty)
    }

    @Test func missedQuestionsComeBackAndNeverRunOut() {
        let round = QuestionRound(passage: PassageLibrary.all[0], count: 3)
        for _ in 0..<200 {
            let asked = round.current!
            #expect(asked.choices.count == 4)
            #expect(!round.answer(asked.question.wrong[0]))
            #expect(round.missed == asked.question)
            round.continueAfterMiss()
        }
        while let asked = round.current { round.answer(asked.question.answer) }
        #expect(round.isFinished)
        #expect(round.correct == 3)
        #expect(round.attempts == 203)
    }
}

@MainActor
struct StreakTests {
    private let today = Date()
    private func ago(_ days: Int...) -> [Date] { days.map { Calendar.current.date(byAdding: .day, value: -$0, to: today)! } }

    @Test func countsDaysInARow() { #expect(Streak.count(readDays: ago(0, 1, 2), today: today) == 3) }
    @Test func todayIsStillOpen() { #expect(Streak.count(readDays: ago(1, 2), today: today) == 2) }
    @Test func oneMissedDayIsARest() { #expect(Streak.count(readDays: ago(0, 1, 3, 4), today: today) == 4) }
    @Test func twoMissedDaysEndIt() { #expect(Streak.count(readDays: ago(0, 1, 4, 5), today: today) == 2) }
    @Test func twoRestsInAWeekEndIt() { #expect(Streak.count(readDays: ago(0, 2, 4, 5), today: today) == 2) }
    @Test func aRestEachWeekIsFine() { #expect(Streak.count(readDays: ago(0, 2, 3, 4, 5, 6, 7, 9), today: today) == 8) }
    @Test func noDaysIsZero() { #expect(Streak.count(readDays: [], today: today) == 0) }
}
