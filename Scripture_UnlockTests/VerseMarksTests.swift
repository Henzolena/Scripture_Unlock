import Foundation
import Testing
@testable import Scripture_Unlock

@MainActor
struct VerseMarksTests {
    @Test func referencesNameRunsAndGaps() {
        let bible = Bible.shared
        #expect(bible.reference(book: 49, chapter: 3, verses: [3]) == "Ephesians 3:3")
        #expect(bible.reference(book: 49, chapter: 3, verses: [5, 3, 4]) == "Ephesians 3:3-5")
        #expect(bible.reference(book: 49, chapter: 3, verses: [3, 4, 5, 7, 9, 10]) == "Ephesians 3:3-5, 7, 9-10")
        #expect(bible.reference(book: 19, chapter: 23, verses: [1, 1, 2]) == "Psalm 23:1-2")
        #expect(bible.reference(book: 49, chapter: 3, verses: []) == "Ephesians 3")
    }

    @Test func copiedTextHasNumbersOnlyForSeveralVerses() {
        let bible = Bible.shared
        let one = bible.verses(book: 43, chapter: 11, from: 35, to: 35, in: .bsb)
        #expect(bible.passageText(one, in: .bsb) == "Jesus wept.\nJohn 11:35 (BSB)")
        let some = bible.verses(book: 19, chapter: 23, from: 1, to: 4, in: .kjv).filter { $0.number != 3 }
        let text = bible.passageText(some, in: .kjv)
        #expect(text.hasPrefix("1 ") && text.contains("The LORD is my shepherd"))
        #expect(text.contains(" 2 He maketh"))
        #expect(text.contains(" … 4 Yea"))
        #expect(text.hasSuffix("\nPsalm 23:1-2, 4 (KJV)"))
    }

    @Test func missingVersesFallBackToTheKingJames() {
        let verses = Bible.shared.verses(book: 40, chapter: 17, numbers: [20, 21], in: .bsb)
        #expect(verses.map(\.number) == [20, 21])
        #expect(verses[1].text.contains("fasting"))
    }

    @Test func marksMadeTogetherAreOnePassage() {
        struct Mark { let book: Int, chapter: Int, verse: Int, at: Date, colour: String }
        let then = Date(timeIntervalSince1970: 1_000), now = Date(timeIntervalSince1970: 2_000)
        let marks = [
            Mark(book: 49, chapter: 3, verse: 4, at: now, colour: "yellow"),
            Mark(book: 49, chapter: 3, verse: 3, at: now, colour: "yellow"),
            Mark(book: 49, chapter: 3, verse: 7, at: now, colour: "green"),
            Mark(book: 43, chapter: 3, verse: 16, at: then, colour: "yellow"),
        ]
        let groups = MarkGroups.make(marks, place: { ($0.book, $0.chapter, $0.verse) }, date: \.at, kind: \.colour)
        #expect(groups.count == 3)
        #expect(groups[0].verses == [3, 4])
        #expect(groups[1].verses == [7])
        #expect(groups[2].book == 43)
    }
}
