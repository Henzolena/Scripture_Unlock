import Foundation
import SQLite3

/// The Bible that ships inside the app (`bible.sqlite`, built by tools/build_bible.py).
/// Every screen gets Scripture from here, so reading never needs the internet.
final class Bible {
    static let shared = Bible()

    struct Book: Identifiable, Hashable {
        let number: Int
        let name: String
        let chapters: Int
        var id: Int { number }
        var isOldTestament: Bool { number <= 39 }
    }

    struct Verse: Identifiable, Hashable {
        let book: Int
        let chapter: Int
        let number: Int
        let text: String
        var id: Int { book * 1_000_000 + chapter * 1_000 + number }
    }

    /// The translations inside `bible.sqlite`. All are public domain (see docs/CONTENT.md).
    enum Translation: String, CaseIterable, Identifiable, Sendable {
        case bsb, web, kjv

        /// Where the user's choice is kept. Views read it with `@AppStorage(Translation.storageKey)`.
        static let storageKey = "bibleTranslation"
        static let standard = Translation.bsb

        static var current: Translation {
            UserDefaults.standard.string(forKey: storageKey).flatMap(Translation.init) ?? standard
        }

        var id: String { rawValue }
        /// Shown wherever the text is quoted.
        var name: String {
            switch self {
            case .bsb: "Berean Standard Bible"
            case .web: "World English Bible"
            case .kjv: "King James Version"
            }
        }
        var shortName: String { rawValue.uppercased() }
    }

    private var db: OpaquePointer?
    private(set) var books: [Book] = []

    /// Held in memory (about 9 MB) for as long as the app runs. SQLite stops answering if
    /// its file is moved or removed while open, which once left a ringing alarm with no verses.
    private let bytes: UnsafeMutableRawBufferPointer

    init(file: URL? = Bundle.main.url(forResource: "bible", withExtension: "sqlite")) {
        let data = file.flatMap { try? Data(contentsOf: $0) } ?? Data()
        bytes = .allocate(byteCount: max(1, data.count), alignment: 16)
        data.copyBytes(to: bytes)
        guard !data.isEmpty, sqlite3_open(":memory:", &db) == SQLITE_OK,
              sqlite3_deserialize(db, "main", bytes.bindMemory(to: UInt8.self).baseAddress, Int64(data.count), Int64(data.count),
                                  UInt32(SQLITE_DESERIALIZE_READONLY)) == SQLITE_OK
        else {
            assertionFailure("bible.sqlite is missing from the app")
            return
        }
        books = rows("select number, name, chapters from book order by number") {
            Book(number: $0.int(0), name: $0.text(1), chapters: $0.int(2))
        }
    }

    isolated deinit {
        sqlite3_close(db)
        bytes.deallocate()
    }

    func book(_ number: Int) -> Book? { books.first { $0.number == number } }

    func verses(book: Int, chapter: Int, from first: Int = 1, to last: Int = 999,
                in translation: Translation = .current) -> [Verse] {
        rows("""
            select book, chapter, verse, text from verse
            where translation = ? and book = ? and chapter = ? and verse between ? and ? order by verse
            """, [translation.rawValue, book, chapter, first, last]) { Self.verse($0) }
    }

    func verses(of passage: Passage, in translation: Translation = .current) -> [Verse] {
        verses(book: passage.book, chapter: passage.chapter, from: passage.firstVerse, to: passage.lastVerse, in: translation)
    }

    func search(_ text: String, limit: Int = 60, in translation: Translation = .current) -> [Verse] {
        let words = text.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty, text.count >= 3 else { return [] }
        let match = words.map { _ in "text like ? escape '\\'" }.joined(separator: " and ")
        let patterns = words.map { word in
            "%" + word.replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "%", with: "\\%")
                .replacingOccurrences(of: "_", with: "\\_") + "%"
        }
        return rows("select book, chapter, verse, text from verse where translation = ? and \(match) order by book, chapter, verse limit \(limit)",
                    [translation.rawValue] + patterns) { Self.verse($0) }
    }

    func reference(book: Int, chapter: Int, first: Int? = nil, last: Int? = nil) -> String {
        let name = self.book(book)?.name ?? ""
        let place = "\(name == "Psalms" ? "Psalm" : name) \(chapter)"
        guard let first else { return place }
        guard let last, last != first else { return "\(place):\(first)" }
        return "\(place):\(first)-\(last)"
    }

    /// "Genesis 1-3", or "Genesis 50; Exodus 1-2" when a reading crosses into the next book.
    func reference(chapters parts: [Reading.Part]) -> String {
        var groups: [(book: Int, first: Int, last: Int)] = []
        for part in parts {
            if let last = groups.last, last.book == part.book, last.last + 1 == part.chapter {
                groups[groups.count - 1].last = part.chapter
            } else {
                groups.append((part.book, part.chapter, part.chapter))
            }
        }
        return groups.map { group in
            guard group.first != group.last else { return reference(book: group.book, chapter: group.first) }
            return "\(self.book(group.book)?.name ?? "") \(group.first)-\(group.last)"
        }.joined(separator: "; ")
    }

    func reference(_ passage: Passage) -> String {
        reference(book: passage.book, chapter: passage.chapter, first: passage.firstVerse, last: passage.lastVerse)
    }

    func reference(_ verse: Verse) -> String {
        reference(book: verse.book, chapter: verse.chapter, first: verse.number)
    }

    // MARK: - SQLite

    private static func verse(_ row: Row) -> Verse {
        Verse(book: row.int(0), chapter: row.int(1), number: row.int(2), text: row.text(3))
    }

    private struct Row {
        let statement: OpaquePointer?
        func int(_ column: Int32) -> Int { Int(sqlite3_column_int64(statement, column)) }
        func text(_ column: Int32) -> String { sqlite3_column_text(statement, column).map { String(cString: $0) } ?? "" }
    }

    private func rows<T>(_ sql: String, _ values: [Any] = [], _ make: (Row) -> T) -> [T] {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else { return [] }
        defer { sqlite3_finalize(statement) }
        let copy = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        for (index, value) in values.enumerated() {
            if let number = value as? Int {
                sqlite3_bind_int64(statement, Int32(index + 1), Int64(number))
            } else {
                sqlite3_bind_text(statement, Int32(index + 1), "\(value)", -1, copy)
            }
        }
        var result: [T] = []
        while sqlite3_step(statement) == SQLITE_ROW { result.append(make(Row(statement: statement))) }
        return result
    }
}
