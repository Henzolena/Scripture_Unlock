import Foundation

/// Questions for any chapter: a verse from the reading with one word hidden, and four words to
/// choose from. The wrong choices come from the same reading, so they sound like the Bible too.
enum MissingWord {
    static let blank = "_____"
    static let prompt = "Which word is missing?"

    static func questions(from verses: [Bible.Verse], count: Int) -> [Passage.Question] {
        var generator = SystemRandomNumberGenerator()
        return questions(from: verses, count: count, using: &generator)
    }

    static func questions(from verses: [Bible.Verse], count: Int,
                          using generator: inout some RandomNumberGenerator) -> [Passage.Question] {
        let pool = Array(Set(verses.flatMap { candidates(in: $0.text).map { $0.word.lowercased() } })).sorted()
        var result: [Passage.Question] = []
        for verse in verses.filter({ $0.text.count >= 30 }).shuffled(using: &generator) {
            guard result.count < count, let hidden = candidates(in: verse.text).randomElement(using: &generator)
            else { continue }
            let inVerse = Set(words(in: verse.text).map { $0.lowercased() })
            let usable = { (word: String) in !inVerse.contains(word) && word != hidden.word.lowercased() }
            let near = pool.filter { usable($0) && abs($0.count - hidden.word.count) <= 3 }
            var wrong = Array(near.shuffled(using: &generator).prefix(3))
            if wrong.count < 3 {
                let more = (pool + fallback).filter { usable($0) && !wrong.contains($0) }
                wrong += Array(Set(more)).sorted().shuffled(using: &generator).prefix(3 - wrong.count)
            }
            var quote = verse.text
            quote.replaceSubrange(hidden.range, with: blank)
            result.append(Passage.Question(prompt: prompt, answer: hidden.word, wrong: wrong, verse: verse.number,
                                           proof: hidden.word, kjvProof: "", book: verse.book, chapter: verse.chapter,
                                           quote: quote))
        }
        // Keep the order of the reading.
        return result.sorted { ($0.book ?? 0, $0.chapter ?? 0, $0.verse) < ($1.book ?? 0, $1.chapter ?? 0, $1.verse) }
    }

    /// Words worth asking about: lower case (so no names and no LORD), five letters or more,
    /// and not a common joining word.
    static func candidates(in text: String) -> [(word: String, range: Range<String.Index>)] {
        text.matches(of: /\p{L}+/).compactMap { match in
            let word = String(match.output)
            guard word.count >= 5, word.first!.isLowercase, !common.contains(word) else { return nil }
            // A word straight after an apostrophe is part of a contraction, like "doesn't".
            if match.range.lowerBound > text.startIndex, "'’".contains(text[text.index(before: match.range.lowerBound)]) { return nil }
            if match.range.upperBound < text.endIndex, "'’".contains(text[match.range.upperBound]) { return nil }
            return (word, match.range)
        }
    }

    private static func words(in text: String) -> [String] { text.matches(of: /\p{L}+/).map { String($0.output) } }

    private static let common: Set<String> = [
        "about", "above", "after", "again", "against", "among", "another", "because", "before", "being",
        "below", "between", "cannot", "could", "didst", "every", "first", "great", "hither", "itself",
        "might", "neither", "never", "other", "others", "ought", "shall", "shalt", "should", "since",
        "their", "theirs", "there", "therefore", "these", "thing", "things", "thither", "those", "though",
        "through", "thyself", "under", "unless", "until", "where", "whereas", "whether", "which", "while",
        "whoever", "whose", "within", "without", "would", "yourself", "yourselves", "himself", "herself",
        "themselves", "ourselves", "myself", "saying", "said",
    ]

    /// Used only when a reading is too short to supply three wrong words.
    private static let fallback = ["mercy", "light", "water", "glory", "peace", "bread", "faith", "grace",
                                   "truth", "house", "river", "stone", "power", "people", "heart", "praise"]
}
