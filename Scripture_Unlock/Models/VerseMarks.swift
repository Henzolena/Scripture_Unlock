import Foundation
import SwiftData
import SwiftUI

/// A verse coloured in, like a highlighter on paper. One colour per verse.
@Model
final class VerseHighlight {
    var book: Int = 1
    var chapter: Int = 1
    var verse: Int = 1
    var colorName: String = HighlightColor.yellow.rawValue
    var markedAt: Date = Date()

    init(book: Int, chapter: Int, verse: Int, color: HighlightColor) {
        self.book = book
        self.chapter = chapter
        self.verse = verse
        colorName = color.rawValue
    }

    var color: HighlightColor { HighlightColor(rawValue: colorName) ?? .yellow }
}

/// A private note on one or more verses of a chapter.
@Model
final class VerseNote {
    var id: UUID = UUID()
    var book: Int = 1
    var chapter: Int = 1
    /// The verses the note is about, in order. They need not be next to each other.
    var verses: [Int] = []
    var text: String = ""
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    init(book: Int, chapter: Int, verses: [Int], text: String) {
        self.book = book
        self.chapter = chapter
        self.verses = verses.sorted()
        self.text = text
    }
}

enum HighlightColor: String, CaseIterable, Identifiable {
    case yellow, green, blue, pink

    var id: String { rawValue }
    var name: String { rawValue.capitalized }

    /// The swatch. The verse background uses it faded, so text stays readable in light and dark.
    var swatch: Color {
        switch self {
        case .yellow: Color(red: 0.98, green: 0.80, blue: 0.25)
        case .green: Color(red: 0.42, green: 0.80, blue: 0.47)
        case .blue: Color(red: 0.40, green: 0.66, blue: 0.98)
        case .pink: Color(red: 0.96, green: 0.50, blue: 0.66)
        }
    }

    var fill: Color { swatch.opacity(0.28) }
}

extension Bible {
    /// "Ephesians 3:3", "Ephesians 3:3-5" or "Ephesians 3:3-5, 7".
    func reference(book: Int, chapter: Int, verses: [Int]) -> String {
        let numbers = Array(Set(verses)).sorted()
        guard let first = numbers.first else { return reference(book: book, chapter: chapter) }
        var runs: [(Int, Int)] = [(first, first)]
        for number in numbers.dropFirst() {
            if number == runs[runs.count - 1].1 + 1 { runs[runs.count - 1].1 = number } else { runs.append((number, number)) }
        }
        let place = reference(book: book, chapter: chapter)
        return place + ":" + runs.map { $0.0 == $0.1 ? "\($0.0)" : "\($0.0)-\($0.1)" }.joined(separator: ", ")
    }

    /// Verses ready to paste or send: the text (numbered when there is more than one verse),
    /// then the reference and the translation. A gap in the numbers is shown with "…".
    func passageText(_ verses: [Verse], in translation: Translation = .current) -> String {
        let sorted = verses.sorted { $0.number < $1.number }
        guard let first = sorted.first else { return "" }
        var body = ""
        for (index, verse) in sorted.enumerated() {
            if index > 0 { body += verse.number == sorted[index - 1].number + 1 ? " " : " … " }
            body += sorted.count > 1 ? "\(verse.number) \(verse.text)" : verse.text
        }
        let place = reference(book: first.book, chapter: first.chapter, verses: sorted.map(\.number))
        return "\(body)\n\(place) (\(translation.shortName))"
    }
}
