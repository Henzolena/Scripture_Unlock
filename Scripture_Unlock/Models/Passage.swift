import Foundation

/// A short daily reading and the questions about it. Built by tools/build_passages.py.
nonisolated struct Passage: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let book: Int
    let chapter: Int
    let firstVerse: Int
    let lastVerse: Int
    let questions: [Question]

    nonisolated struct Question: Codable, Hashable, Sendable {
        let prompt: String
        let answer: String
        let wrong: [String]
        /// The verse that holds the answer, and the exact words that prove it in the BSB and the KJV.
        let verse: Int
        let proof: String
        let kjvProof: String
        /// Set only on missing-word questions: where the verse is (a plan day can span several
        /// chapters and books) and the verse with its word blanked out.
        var book: Int? = nil
        var chapter: Int? = nil
        var quote: String? = nil
    }
}

/// The readings that ship with the app. Works with no internet.
enum PassageLibrary {
    static let all: [Passage] = {
        guard let url = Bundle.main.url(forResource: "passages", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let passages = try? JSONDecoder().decode([Passage].self, from: data)
        else { return [] }
        return passages
    }()

    /// The same reading for everyone on a given date, in order, then round again.
    static func forDay(_ date: Date = Date(), calendar: Calendar = .current) -> Passage? {
        guard !all.isEmpty else { return nil }
        let start = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1))!
        let days = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: date)).day ?? 0
        return all[((days % all.count) + all.count) % all.count]
    }
}
