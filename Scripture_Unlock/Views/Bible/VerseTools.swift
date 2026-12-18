import SwiftData
import SwiftUI

/// Write, change or delete a private note on some verses.
struct NoteEditor: View {
    let book: Int
    let chapter: Int
    let verses: [Int]
    let note: VerseNote?
    var onDone: () -> Void = {}

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Bible.Translation.storageKey) private var translation = Bible.Translation.standard
    @State private var text = ""
    @FocusState private var isTyping: Bool

    private var reference: String { Bible.shared.reference(book: book, chapter: chapter, verses: verses) }
    private var quoted: [Bible.Verse] {
        Bible.shared.verses(book: book, chapter: chapter, from: verses.min() ?? 1, to: verses.max() ?? 1, in: translation)
            .filter { verses.contains($0.number) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VerseText(verses: quoted)
                        .padding(16)
                        .background(Theme.card, in: .rect(cornerRadius: 16))
                    TextField("What does this say to you?", text: $text, axis: .vertical)
                        .lineLimit(6...)
                        .font(.body)
                        .focused($isTyping)
                        .padding(16)
                        .background(Theme.card, in: .rect(cornerRadius: 16))
                    if note != nil {
                        Button("Delete note", role: .destructive) {
                            if let note { context.delete(note) }
                            finish()
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
                .padding(20)
                .page()
            }
            .background(Theme.background)
            .navigationTitle(reference)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save).disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && note == nil)
                }
            }
            .onAppear {
                text = note?.text ?? ""
                isTyping = true
            }
        }
    }

    private func save() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let note {
            if trimmed.isEmpty { context.delete(note) } else {
                note.text = trimmed
                note.updatedAt = Date()
            }
        } else if !trimmed.isEmpty {
            context.insert(VerseNote(book: book, chapter: chapter, verses: verses, text: trimmed))
        }
        finish()
    }

    private func finish() {
        try? context.save()
        onDone()
        dismiss()
    }
}

/// Share the verses as a picture card or as text.
struct SharePassageView: View {
    let verses: [Bible.Verse]
    let translation: Bible.Translation

    @Environment(\.dismiss) private var dismiss
    @Environment(\.displayScale) private var displayScale
    @State private var image: Image?

    private var reference: String {
        guard let first = verses.first else { return "" }
        return Bible.shared.reference(book: first.book, chapter: first.chapter, verses: verses.map(\.number))
            + " (\(translation.shortName))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VerseCard(verses: verses, reference: reference)
                        .clipShape(.rect(cornerRadius: 20))
                        .shadow(color: .black.opacity(0.25), radius: 12, y: 6)
                        .accessibilityElement(children: .combine)
                    if let image {
                        ShareLink(item: image, preview: SharePreview(reference, image: image)) {
                            Label("Share picture", systemImage: "photo")
                                .font(.headline).frame(maxWidth: .infinity, minHeight: 52)
                        }
                        .buttonStyle(.borderedProminent).tint(Theme.navy)
                    }
                    ShareLink(item: Bible.shared.passageText(verses, in: translation)) {
                        Label("Share text", systemImage: "text.quote")
                            .font(.headline).frame(maxWidth: .infinity, minHeight: 52)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(20)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .background(Theme.background)
            .navigationTitle("Share")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .task { render() }
        }
    }

    /// A 1080-pixel-wide picture of the card, sharp enough for social media.
    private func render() {
        let renderer = ImageRenderer(content: VerseCard(verses: verses, reference: reference))
        renderer.scale = 1080 / VerseCard.width
        if let picture = renderer.uiImage { image = Image(uiImage: picture) }
    }
}

/// The picture people share: the verses on the app's night blue, with the reference in gold.
struct VerseCard: View {
    static let width: CGFloat = 400

    let verses: [Bible.Verse]
    let reference: String

    private var text: String {
        let sorted = verses.sorted { $0.number < $1.number }
        return sorted.enumerated().map { index, verse in
            let gap = index > 0 && verse.number != sorted[index - 1].number + 1 ? "… " : ""
            return gap + (sorted.count > 1 ? "\(verse.number) " : "") + verse.text
        }
        .joined(separator: " ")
    }

    /// Smaller type for longer passages, so the card stays a sensible shape.
    private var size: CGFloat {
        switch text.count {
        case ..<160: 26
        case ..<400: 21
        case ..<900: 17
        default: 14
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: "quote.opening").font(.system(size: 26, weight: .bold)).foregroundStyle(Theme.gold)
            Text(text)
                .font(.system(size: size, design: .serif))
                .lineSpacing(size * 0.3)
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text(reference).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.gold)
            Text("Scripture Unlock").font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.45))
        }
        .padding(32)
        .frame(width: Self.width, alignment: .leading)
        .background(LinearGradient(colors: [Theme.navy, Theme.night], startPoint: .topLeading, endPoint: .bottomTrailing))
        .environment(\.colorScheme, .dark)
    }
}

/// The selected verses in every Bible in the app, one under another.
struct CompareView: View {
    let book: Int
    let chapter: Int
    let verses: [Int]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Bible.Translation.allCases) { translation in
                    let text = Bible.shared.verses(book: book, chapter: chapter, from: verses.min() ?? 1,
                                                   to: verses.max() ?? 1, in: translation)
                        .filter { verses.contains($0.number) }
                    Section("\(translation.name) (\(translation.shortName))") {
                        if text.isEmpty {
                            Text("This Bible leaves these verses out.").foregroundStyle(.secondary)
                        } else {
                            VerseText(verses: text).padding(.vertical, 6)
                        }
                    }
                    .listRowBackground(Theme.card)
                }
            }
            .scrollContentBackground(.hidden)
            .readableList()
            .background(Theme.background)
            .navigationTitle(Bible.shared.reference(book: book, chapter: chapter, verses: verses))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
