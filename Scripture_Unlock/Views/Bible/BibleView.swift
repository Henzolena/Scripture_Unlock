import SwiftUI

/// Find a book, or search the text.
struct BibleView: View {
    struct Place: Hashable {
        var book: Int
        var chapter: Int
        var verse: Int?
    }

    @AppStorage("lastBook") private var lastBook = 43
    @AppStorage("lastChapter") private var lastChapter = 1
    @State private var search = ""
    @State private var results: [Bible.Verse] = []

    var body: some View {
        NavigationStack {
            List {
                if search.isEmpty { library } else { found }
            }
            .scrollContentBackground(.hidden)
            .readableList()
            .background(Theme.background)
            .screenTitle("Bible")
            .searchable(text: $search, prompt: "Search the Bible")
            .task(id: search) {
                try? await Task.sleep(for: .milliseconds(250))
                if !Task.isCancelled { results = Bible.shared.search(search) }
            }
            .navigationDestination(for: Bible.Book.self) { ChapterPicker(book: $0) }
            .navigationDestination(for: Place.self) { ReaderView(book: $0.book, chapter: $0.chapter, verse: $0.verse) }
        }
    }

    @ViewBuilder
    private var library: some View {
        Section {
            NavigationLink(value: Place(book: lastBook, chapter: lastChapter)) {
                Label("Continue: \(Bible.shared.reference(book: lastBook, chapter: lastChapter))", systemImage: "bookmark.fill")
            }
        }
        .listRowBackground(Theme.card)
        Section("New Testament") { books { !$0.isOldTestament } }.listRowBackground(Theme.card)
        Section("Old Testament") { books { $0.isOldTestament } }.listRowBackground(Theme.card)
    }

    private func books(_ include: @escaping (Bible.Book) -> Bool) -> some View {
        ForEach(Bible.shared.books.filter(include)) { NavigationLink($0.name, value: $0) }
    }

    @ViewBuilder
    private var found: some View {
        if results.isEmpty {
            Text(search.count < 3 ? "Type at least 3 letters." : "Nothing found.").foregroundStyle(.secondary)
                .listRowBackground(Color.clear)
        }
        ForEach(results) { verse in
            NavigationLink(value: Place(book: verse.book, chapter: verse.chapter, verse: verse.number)) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Bible.shared.reference(verse)).font(.subheadline.bold()).foregroundStyle(Theme.goldText)
                    Text(verse.text).fontDesign(.serif).lineLimit(3)
                }
            }
        }
        .listRowBackground(Theme.card)
    }
}

struct ChapterPicker: View {
    let book: Bible.Book

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60), spacing: 10)], spacing: 10) {
                ForEach(1...max(1, book.chapters), id: \.self) { chapter in
                    NavigationLink(value: BibleView.Place(book: book.number, chapter: chapter)) {
                        Text("\(chapter)").font(.title3)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Theme.card, in: .rect(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Chapter \(chapter)")
                }
            }
            .padding(20)
            .page()
        }
        .background(Theme.background)
        .navigationTitle(book.name)
    }
}
