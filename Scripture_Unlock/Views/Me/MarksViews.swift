import SwiftData
import SwiftUI

/// Verses marked in one go (saved or highlighted together), shown as one passage.
struct MarkGroup<Item>: Identifiable {
    let book: Int
    let chapter: Int
    let verses: [Int]
    let items: [Item]
    let date: Date
    let id: String
}

enum MarkGroups {
    /// Groups marks made at the same moment in the same chapter (and with the same `kind`, such
    /// as a highlight colour). Newest first.
    static func make<Item>(_ items: [Item], place: (Item) -> (book: Int, chapter: Int, verse: Int),
                           date: (Item) -> Date, kind: (Item) -> String = { _ in "" }) -> [MarkGroup<Item>] {
        let buckets = Dictionary(grouping: items) { item in
            let at = place(item)
            return "\(at.book)-\(at.chapter)-\(date(item).timeIntervalSinceReferenceDate)-\(kind(item))"
        }
        return buckets.map { key, members in
            let at = place(members[0])
            return MarkGroup(book: at.book, chapter: at.chapter, verses: members.map { place($0).verse }.sorted(),
                             items: members, date: date(members[0]), id: key)
        }
        .sorted {
            $0.date != $1.date ? $0.date > $1.date
                : ($0.book, $0.chapter, $0.verses.first ?? 0) < ($1.book, $1.chapter, $1.verses.first ?? 0)
        }
    }
}

extension Bible {
    /// The verses in the chosen Bible. A few verses (Matthew 17:21 and others) have no BSB or
    /// WEB text, so those fall back to the KJV.
    func verses(book: Int, chapter: Int, numbers: [Int], in translation: Translation = .current) -> [Verse] {
        guard let first = numbers.min(), let last = numbers.max() else { return [] }
        let chosen = verses(book: book, chapter: chapter, from: first, to: last, in: translation)
        let fallback = translation == .kjv ? [] : verses(book: book, chapter: chapter, from: first, to: last, in: .kjv)
        return numbers.sorted().compactMap { number in
            chosen.first { $0.number == number } ?? fallback.first { $0.number == number }
        }
    }
}

/// One row in Saved verses, Highlights or Notes.
struct PassageRow: View {
    let book: Int
    let chapter: Int
    let verses: [Int]
    var colour: HighlightColor?
    var note: String?

    @AppStorage(Bible.Translation.storageKey) private var translation = Bible.Translation.standard
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var text: String {
        let found = Bible.shared.verses(book: book, chapter: chapter, numbers: verses, in: translation)
        return found.map { found.count > 1 ? "\($0.number) \($0.text)" : $0.text }.joined(separator: " ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: sizeClass == .regular ? 8 : 4) {
            HStack(spacing: 8) {
                if let colour {
                    Circle().fill(colour.swatch).frame(width: 12, height: 12).accessibilityLabel(colour.name)
                }
                Text(Bible.shared.reference(book: book, chapter: chapter, verses: verses))
                    .font(.subheadline.bold()).foregroundStyle(Theme.goldText)
            }
            if let note {
                Text(note).font(sizeClass == .regular ? .title3 : .body)
                Text(text).fontDesign(.serif).font(.subheadline).foregroundStyle(.secondary).lineLimit(3)
            } else {
                Text(text).fontDesign(.serif)
                    .font(sizeClass == .regular ? .title3 : .body)
                    .lineSpacing(sizeClass == .regular ? 6 : 0)
            }
        }
        .padding(.vertical, sizeClass == .regular ? 14 : 2)
    }
}

/// The lists in Me share one look.
private struct MarkList<Empty: View, Content: View>: View {
    let title: String
    let isEmpty: Bool
    let empty: Empty
    @ViewBuilder let content: Content

    var body: some View {
        List { content.listRowBackground(Theme.card) }
            .scrollContentBackground(.hidden)
            .readableList()
            .background(Theme.background)
            .overlay { if isEmpty { empty } }
            .navigationTitle(title)
    }
}

struct SavedVersesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedVerse.savedAt, order: .reverse) private var saved: [SavedVerse]

    var body: some View {
        let groups = MarkGroups.make(saved, place: { ($0.book, $0.chapter, $0.verse) }, date: \.savedAt)
        MarkList(title: "Saved verses", isEmpty: saved.isEmpty,
                 empty: ContentUnavailableView("No saved verses", systemImage: "bookmark",
                                               description: Text("In the Bible, tap verses and choose Save."))) {
            ForEach(groups) { group in
                NavigationLink { ReaderView(book: group.book, chapter: group.chapter, verse: group.verses.first) } label: {
                    PassageRow(book: group.book, chapter: group.chapter, verses: group.verses)
                }
            }
            .onDelete { offsets in
                for index in offsets { groups[index].items.forEach(context.delete) }
                try? context.save()
            }
        }
    }
}

struct HighlightsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \VerseHighlight.markedAt, order: .reverse) private var highlights: [VerseHighlight]

    var body: some View {
        let groups = MarkGroups.make(highlights, place: { ($0.book, $0.chapter, $0.verse) }, date: \.markedAt, kind: \.colorName)
        MarkList(title: "Highlights", isEmpty: highlights.isEmpty,
                 empty: ContentUnavailableView("No highlights", systemImage: "highlighter",
                                               description: Text("In the Bible, tap verses and choose a colour."))) {
            ForEach(groups) { group in
                NavigationLink { ReaderView(book: group.book, chapter: group.chapter, verse: group.verses.first) } label: {
                    PassageRow(book: group.book, chapter: group.chapter, verses: group.verses, colour: group.items.first?.color)
                }
            }
            .onDelete { offsets in
                for index in offsets { groups[index].items.forEach(context.delete) }
                try? context.save()
            }
        }
    }
}

struct NotesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \VerseNote.updatedAt, order: .reverse) private var notes: [VerseNote]

    var body: some View {
        MarkList(title: "Notes", isEmpty: notes.isEmpty,
                 empty: ContentUnavailableView("No notes", systemImage: "note.text",
                                               description: Text("In the Bible, tap verses and choose Note."))) {
            ForEach(notes) { note in
                NavigationLink { ReaderView(book: note.book, chapter: note.chapter, verse: note.verses.first) } label: {
                    PassageRow(book: note.book, chapter: note.chapter, verses: note.verses, note: note.text)
                }
            }
            .onDelete { offsets in
                for index in offsets { context.delete(notes[index]) }
                try? context.save()
            }
        }
    }
}
