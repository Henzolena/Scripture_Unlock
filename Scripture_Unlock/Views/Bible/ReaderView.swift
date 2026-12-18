import SwiftData
import SwiftUI

/// One chapter. Tap a verse to save, copy or share it.
struct ReaderView: View {
    @State var book: Int
    @State var chapter: Int
    @State var verse: Int?

    @Environment(\.modelContext) private var context
    @Query private var saved: [SavedVerse]
    @AppStorage("lastBook") private var lastBook = 43
    @AppStorage("lastChapter") private var lastChapter = 1
    @AppStorage(Bible.Translation.storageKey) private var translation = Bible.Translation.standard
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var verses: [Bible.Verse] { Bible.shared.verses(book: book, chapter: chapter, in: translation) }
    private var selected: Bible.Verse? { verses.first { $0.number == verse } }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: VerseSpacing.of(sizeClass)) {
                    ForEach(verses) { item in
                        row(item).id(item.number)
                    }
                    Text(translation.name).font(.footnote).foregroundStyle(.secondary).padding(.top, 8)
                    if let next = neighbour(1) {
                        MainButton(title: "Next: \(Bible.shared.reference(book: next.0, chapter: next.1))") { move(1) }
                            .padding(.top, 8)
                    }
                    if let previous = neighbour(-1) {
                        Button("Back to \(Bible.shared.reference(book: previous.0, chapter: previous.1))") { move(-1) }
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, sizeClass == .regular ? 32 : 20)
                .page()
            }
            .background(Theme.background)
            .onAppear {
                remember()
                if let verse { scroll.scrollTo(verse, anchor: .center) }
            }
            .onChange(of: [book, chapter]) {
                remember()
                scroll.scrollTo(1, anchor: .top)
            }
        }
        .navigationTitle(Bible.shared.reference(book: book, chapter: chapter))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom) { if let selected { actions(selected) } }
        .animation(.snappy, value: verse)
    }

    private func row(_ item: Bible.Verse) -> some View {
        let isSaved = savedVerse(item) != nil
        return Button { verse = verse == item.number ? nil : item.number } label: {
            item.numbered(isSaved: isSaved)
                .verseStyle().multilineTextAlignment(.leading)
                .padding(verse == item.number ? 12 : 0)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(verse == item.number ? Theme.gold.opacity(0.22) : .clear, in: .rect(cornerRadius: 12))
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Verse \(item.number). \(item.text)\(isSaved ? " Saved." : "")")
    }

    private func actions(_ item: Bible.Verse) -> some View {
        let existing = savedVerse(item)
        return HStack {
            Button(existing == nil ? "Save" : "Saved", systemImage: existing == nil ? "bookmark" : "bookmark.fill") {
                if let existing { context.delete(existing) } else {
                    context.insert(SavedVerse(book: item.book, chapter: item.chapter, verse: item.number))
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            Button("Copy", systemImage: "doc.on.doc") {
                UIPasteboard.general.string = item.shareText
                verse = nil
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            ShareLink(item: item.shareText).frame(maxWidth: .infinity, minHeight: 44)
        }
        .font(.subheadline.weight(.semibold))
        .padding(.vertical, 8)
        .background(.regularMaterial, in: .rect(cornerRadius: 18))
        .frame(maxWidth: Layout.pageWidth - 40)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func savedVerse(_ item: Bible.Verse) -> SavedVerse? {
        saved.first { $0.book == item.book && $0.chapter == item.chapter && $0.verse == item.number }
    }

    private func remember() {
        lastBook = book
        lastChapter = chapter
    }

    /// The chapter before or after this one, crossing into the next book when needed.
    private func neighbour(_ step: Int) -> (Int, Int)? {
        if let current = Bible.shared.book(book), (1...current.chapters).contains(chapter + step) { return (book, chapter + step) }
        guard let next = Bible.shared.book(book + step) else { return nil }
        return (next.number, step > 0 ? 1 : next.chapters)
    }

    private func move(_ step: Int) {
        guard let place = neighbour(step) else { return }
        verse = nil
        (book, chapter) = place
    }
}

extension Bible.Verse {
    var shareText: String { "\(text)\n\(Bible.shared.reference(self)) (\(Bible.Translation.current.shortName))" }
}
