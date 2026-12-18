import SwiftData
import SwiftUI

/// One chapter. Tap verses to select them, then highlight, note, save, copy, share or compare.
struct ReaderView: View {
    @State private var book: Int
    @State private var chapter: Int
    /// The verse to show first, from search or a saved verse, and the chapter it is in. It starts
    /// selected. Each chapter gets a new scroll view, so this is used only in its own chapter.
    private let start: Int?
    private let startPlace: Int
    @State private var selection: Set<Int>
    @State private var sheet: Sheet?
    @State private var copied = 0

    @Environment(\.modelContext) private var context
    @Query private var saved: [SavedVerse]
    @Query private var highlights: [VerseHighlight]
    @Query private var notes: [VerseNote]
    @AppStorage("lastBook") private var lastBook = 43
    @AppStorage("lastChapter") private var lastChapter = 1
    @AppStorage(Bible.Translation.storageKey) private var translation = Bible.Translation.standard
    @Environment(\.horizontalSizeClass) private var sizeClass

    enum Sheet: Identifiable {
        case note, share, compare
        var id: Self { self }
    }

    init(book: Int, chapter: Int, verse: Int? = nil) {
        _book = State(initialValue: book)
        _chapter = State(initialValue: chapter)
        start = verse
        startPlace = book * 1_000 + chapter
        _selection = State(initialValue: verse.map { [$0] } ?? [])
    }

    private var place: Int { book * 1_000 + chapter }
    private var verses: [Bible.Verse] { Bible.shared.verses(book: book, chapter: chapter, in: translation) }
    private var selected: [Bible.Verse] { verses.filter { selection.contains($0.number) } }
    private var selectedNumbers: [Int] { selection.sorted() }

    // What is marked in this chapter.
    private var savedHere: [SavedVerse] { saved.filter { $0.book == book && $0.chapter == chapter } }
    private var highlightsHere: [VerseHighlight] { highlights.filter { $0.book == book && $0.chapter == chapter } }
    private var notesHere: [VerseNote] { notes.filter { $0.book == book && $0.chapter == chapter } }
    /// The note that covers every selected verse, if there is one. Tapping one verse of a noted
    /// passage opens that note; selecting more than it covers starts a new note.
    private var noteForSelection: VerseNote? {
        notesHere.sorted { $0.updatedAt > $1.updatedAt }.first { selection.isSubset(of: $0.verses) }
    }

    var body: some View {
        let savedSet = Set(savedHere.map(\.verse))
        let colours = Dictionary(highlightsHere.map { ($0.verse, $0.color) }, uniquingKeysWith: { first, _ in first })
        let noted = Set(notesHere.flatMap(\.verses))
        ScrollViewReader { scroll in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: VerseSpacing.of(sizeClass)) {
                    ForEach(verses) { item in
                        row(item, isSaved: savedSet.contains(item.number), colour: colours[item.number],
                            hasNote: noted.contains(item.number))
                            .id(item.number)
                    }
                    Text(translation.name).font(.footnote).foregroundStyle(.secondary).padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, sizeClass == .regular ? 32 : 20)
                .page()
            }
            // A new scroll view for each chapter. Reusing one kept the old chapter's rows on
            // screen after "Next" (rows are tagged by verse number, which every chapter shares).
            // A new one also starts at the top.
            .id(place)
            .background(Theme.background)
            .onAppear {
                remember()
                if let start, place == startPlace { scroll.scrollTo(start, anchor: .center) }
            }
            .onChange(of: [book, chapter]) { remember() }
        }
        .navigationTitle(Bible.shared.reference(book: book, chapter: chapter))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.hidden, for: .tabBar)
        // Previous and next chapter stay on screen, so nobody has to scroll to the end to move on.
        .toolbar {
            ToolbarItemGroup(placement: .bottomBar) {
                if let previous = neighbour(-1) {
                    Button { move(-1) } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "chevron.left")
                            Text(Bible.shared.reference(book: previous.0, chapter: previous.1))
                        }
                    }
                    .accessibilityLabel("Previous chapter, \(Bible.shared.reference(book: previous.0, chapter: previous.1))")
                }
                Spacer()
                if let next = neighbour(1) {
                    Button { move(1) } label: {
                        HStack(spacing: 6) {
                            Text(Bible.shared.reference(book: next.0, chapter: next.1))
                            Image(systemName: "chevron.right")
                        }
                    }
                    .accessibilityLabel("Next chapter, \(Bible.shared.reference(book: next.0, chapter: next.1))")
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !selection.isEmpty { actions(colours: colours, savedSet: savedSet) }
        }
        .animation(.snappy, value: selection)
        .sensoryFeedback(.success, trigger: copied)
        .sheet(item: $sheet) { kind in
            switch kind {
            case .note:
                NoteEditor(book: book, chapter: chapter, verses: noteForSelection?.verses ?? selectedNumbers,
                           note: noteForSelection) { selection = [] }
            case .share:
                SharePassageView(verses: selected, translation: translation)
            case .compare:
                CompareView(book: book, chapter: chapter, verses: selectedNumbers)
            }
        }
    }

    private func row(_ item: Bible.Verse, isSaved: Bool, colour: HighlightColor?, hasNote: Bool) -> some View {
        let isSelected = selection.contains(item.number)
        return Button { toggle(item.number) } label: {
            item.numbered(isSaved: isSaved, hasNote: hasNote)
                .verseStyle().multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                // Drawn outside the text's frame, so marking a verse never moves its words.
                .background {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(colour?.fill ?? (isSelected ? Theme.gold.opacity(0.12) : .clear))
                        .padding(.horizontal, -10).padding(.vertical, -5)
                }
                .overlay {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.accent, lineWidth: 2)
                            .padding(.horizontal, -10).padding(.vertical, -5)
                    }
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityText(item, isSaved: isSaved, colour: colour, hasNote: hasNote))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Selects the verse. Select more to act on several.")
    }

    private func accessibilityText(_ item: Bible.Verse, isSaved: Bool, colour: HighlightColor?, hasNote: Bool) -> String {
        var text = "Verse \(item.number). \(item.text)"
        if let colour { text += " Highlighted \(colour.name.lowercased())." }
        if isSaved { text += " Saved." }
        if hasNote { text += " Has a note." }
        return text
    }

    // MARK: - Actions on the selection

    private func actions(colours: [Int: HighlightColor], savedSet: Set<Int>) -> some View {
        let chosen = selectedNumbers
        let chosenColours = Set(chosen.compactMap { colours[$0] })
        let allColoured = chosen.allSatisfy { colours[$0] != nil }
        let allSaved = chosen.allSatisfy(savedSet.contains)
        return VStack(spacing: 10) {
            HStack {
                Text(Bible.shared.reference(book: book, chapter: chapter, verses: chosen))
                    .font(.subheadline.bold()).foregroundStyle(Theme.goldText)
                    .lineLimit(1).truncationMode(.middle)
                Spacer()
                Button("Clear selection", systemImage: "xmark.circle.fill") { selection = [] }
                    .labelStyle(.iconOnly).font(.title2).foregroundStyle(.secondary)
                    .frame(minWidth: 44, minHeight: 32)
            }
            HStack(spacing: 6) {
                ForEach(HighlightColor.allCases) { colour in
                    let isOn = allColoured && chosenColours == [colour]
                    Button { highlight(isOn ? nil : colour) } label: {
                        Circle().fill(colour.swatch).frame(width: 30, height: 30)
                            .overlay {
                                if isOn { Image(systemName: "checkmark").font(.footnote.bold()).foregroundStyle(.black.opacity(0.7)) }
                            }
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isOn ? "Remove \(colour.name.lowercased()) highlight" : "Highlight \(colour.name.lowercased())")
                }
                if !chosenColours.isEmpty {
                    Button { highlight(nil) } label: {
                        Image(systemName: "circle.slash").font(.title2).foregroundStyle(.secondary)
                            .frame(width: 44, height: 44).contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove highlight")
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 0) {
                tool(noteForSelection == nil ? "Note" : "Edit note", "note.text") { sheet = .note }
                tool(allSaved ? "Saved" : "Save", allSaved ? "bookmark.fill" : "bookmark") { save(remove: allSaved) }
                tool("Copy", "doc.on.doc") {
                    UIPasteboard.general.string = Bible.shared.passageText(selected, in: translation)
                    copied += 1
                    selection = []
                }
                tool("Share", "square.and.arrow.up") { sheet = .share }
                tool("Compare", "text.book.closed") { sheet = .compare }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(.regularMaterial, in: .rect(cornerRadius: 22))
        .frame(maxWidth: Layout.pageWidth - 40)
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func tool(_ title: String, _ image: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                // A fixed box, so every label sits on the same line whatever the icon's shape.
                Image(systemName: image).font(.title3).frame(height: 28)
                Text(title).font(.caption).lineLimit(1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Theme.accent)
    }

    private func toggle(_ number: Int) {
        if selection.contains(number) { selection.remove(number) } else { selection.insert(number) }
    }

    /// Colours the selected verses, or clears their highlight when `colour` is nil.
    private func highlight(_ colour: HighlightColor?) {
        // One time for the whole selection, so Highlights shows it as one passage.
        let now = Date()
        for number in selection {
            let existing = highlightsHere.filter { $0.verse == number }
            guard let colour else {
                existing.forEach(context.delete)
                continue
            }
            if let first = existing.first {
                first.colorName = colour.rawValue
                first.markedAt = now
                existing.dropFirst().forEach(context.delete)
            } else {
                let mark = VerseHighlight(book: book, chapter: chapter, verse: number, color: colour)
                mark.markedAt = now
                context.insert(mark)
            }
        }
        try? context.save()
        selection = []
    }

    /// Saves the selected verses together, so Saved verses shows them as one passage.
    private func save(remove: Bool) {
        if remove {
            savedHere.filter { selection.contains($0.verse) }.forEach(context.delete)
        } else {
            let now = Date()
            for number in selection where !savedHere.contains(where: { $0.verse == number }) {
                let item = SavedVerse(book: book, chapter: chapter, verse: number)
                item.savedAt = now
                context.insert(item)
            }
        }
        try? context.save()
        selection = []
    }

    // MARK: - Chapters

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
        selection = []
        (book, chapter) = place
    }
}
