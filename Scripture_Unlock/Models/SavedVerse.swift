import Foundation
import SwiftData

/// A verse the user chose to keep.
@Model
final class SavedVerse {
    var book: Int = 1
    var chapter: Int = 1
    var verse: Int = 1
    var savedAt: Date = Date()

    init(book: Int, chapter: Int, verse: Int) {
        self.book = book
        self.chapter = chapter
        self.verse = verse
    }
}
