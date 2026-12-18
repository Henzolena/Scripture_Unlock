import Foundation

/// What the alarm and the Today screen open: one of the 30 hand-picked passages, or one day of
/// a reading plan (one or more whole chapters).
struct Reading: Identifiable, Hashable {
    /// A chapter, or part of one.
    struct Part: Hashable {
        let book: Int
        let chapter: Int
        var first = 1
        var last = 999
    }

    let id: String
    /// The big line: "The lost sheep", or "Genesis 1-3" for a plan day.
    let title: String
    /// The small line: "Luke 15:3-7", or "Day 1 of 365".
    let detail: String
    /// What was read, for "You read ...".
    let reference: String
    let parts: [Part]
    /// Questions written for this passage. Plan days have none and get missing-word questions.
    let questions: [Passage.Question]
    /// The plan day this is, so finishing it moves the plan on.
    var plan: ReadingPlan?
    var day: Int?

    init(passage: Passage) {
        id = passage.id
        title = passage.title
        detail = Bible.shared.reference(passage)
        reference = detail
        parts = [Part(book: passage.book, chapter: passage.chapter, first: passage.firstVerse, last: passage.lastVerse)]
        questions = passage.questions
    }

    init(plan: ReadingPlan, day: Int, parts: [Part], dayCount: Int) {
        id = "\(plan.rawValue)-\(day)"
        title = Bible.shared.reference(chapters: parts)
        detail = "Day \(day + 1) of \(dayCount)"
        reference = title
        self.parts = parts
        questions = []
        self.plan = plan
        self.day = day
    }

    /// The verses of each part, in the chosen translation. A heading is given only when the
    /// reading spans more than one chapter.
    func sections(in translation: Bible.Translation = .current) -> [(heading: String?, verses: [Bible.Verse])] {
        parts.map { part in
            let heading = parts.count > 1 ? Bible.shared.reference(book: part.book, chapter: part.chapter) : nil
            return (heading, Bible.shared.verses(book: part.book, chapter: part.chapter, from: part.first, to: part.last, in: translation))
        }
    }
}
