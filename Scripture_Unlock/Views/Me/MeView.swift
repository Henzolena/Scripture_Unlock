import SwiftData
import SwiftUI

/// Progress, saved verses and settings, on one page.
struct MeView: View {
    @Environment(AlarmCenter.self) private var center
    @Environment(\.openURL) private var openURL
    @Query private var entries: [StreakEntry]
    @Query private var saved: [SavedVerse]
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage(Bible.Translation.storageKey) private var translation = Bible.Translation.standard

    private var readDays: [Date] { entries.filter { $0.dismissedAt != nil }.map(\.date) }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    Section {
                        HStack {
                            number(Streak.count(readDays: readDays), "Days in a row")
                            Divider()
                            number(readDays.count, "Days read")
                        }
                        .padding(.vertical, 8)
                    } footer: { Text("Miss one day a week and your streak continues.") }

                    Section {
                        NavigationLink { SavedVersesView() } label: {
                            LabeledContent { Text("\(saved.count)") } label: { Label("Saved verses", systemImage: "bookmark") }
                        }
                        NavigationLink { AlarmsView() } label: { Label("Alarms", systemImage: "alarm") }
                    }

                    Section("Settings") {
                        Picker(selection: $translation) {
                            ForEach(Bible.Translation.allCases) { Text("\($0.name) (\($0.shortName))").tag($0) }
                        } label: { Label("Bible", systemImage: "book") }
                        Picker(selection: $appearance) {
                            Text("Same as device").tag("system")
                            Text("Light").tag("light")
                            Text("Dark").tag("dark")
                        } label: { Label("Appearance", systemImage: "circle.lefthalf.filled") }
                        if center.isAllowed == false {
                            Button("Let alarms ring", systemImage: "exclamationmark.triangle") {
                                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                            }
                        }
                    }

                    Section {
                        NavigationLink { PrivacyView() } label: { Label("Privacy", systemImage: "hand.raised") }
                    } footer: { Text("Scripture Unlock \(Bundle.main.version) (\(Bundle.main.buildNumber))") }
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .readableList()
            .background(Theme.background)
            .screenTitle("Me")
        }
    }

    private func number(_ value: Int, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text("\(value)").font(.largeTitle.bold()).fontDesign(.serif).foregroundStyle(Theme.goldText)
            Text(label).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct SavedVersesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \SavedVerse.savedAt, order: .reverse) private var saved: [SavedVerse]
    @AppStorage(Bible.Translation.storageKey) private var translation = Bible.Translation.standard
    @Environment(\.horizontalSizeClass) private var sizeClass

    /// A few verses (Matthew 17:21 and others) have no BSB text, so those fall back to the KJV.
    private func text(of item: SavedVerse) -> Bible.Verse? {
        Bible.shared.verses(book: item.book, chapter: item.chapter, from: item.verse, to: item.verse, in: translation).first
            ?? Bible.shared.verses(book: item.book, chapter: item.chapter, from: item.verse, to: item.verse, in: .kjv).first
    }

    var body: some View {
        List {
            ForEach(saved) { item in
                if let verse = text(of: item) {
                    NavigationLink { ReaderView(book: item.book, chapter: item.chapter, verse: item.verse) } label: {
                        VStack(alignment: .leading, spacing: sizeClass == .regular ? 8 : 4) {
                            Text(Bible.shared.reference(verse)).font(.subheadline.bold()).foregroundStyle(Theme.goldText)
                            Text(verse.text).fontDesign(.serif)
                                .font(sizeClass == .regular ? .title3 : .body)
                                .lineSpacing(sizeClass == .regular ? 6 : 0)
                        }
                        .padding(.vertical, sizeClass == .regular ? 14 : 2)
                    }
                }
            }
            .onDelete { for item in $0.map({ saved[$0] }) { context.delete(item) } }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .readableList()
        .background(Theme.background)
        .overlay {
            if saved.isEmpty {
                ContentUnavailableView("No saved verses", systemImage: "bookmark",
                                       description: Text("In the Bible, tap a verse and choose Save."))
            }
        }
        .navigationTitle("Saved verses")
    }
}

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Your reading stays on your device.").font(.title2.bold()).fontDesign(.serif)
                Text("There is no account. This app does not collect, send or sell any information about you.")
                Text("Your alarms, reading days and saved verses are stored on this device. They may be included in your own backup. Deleting the app deletes them.")
                Text("The Bible and the questions are inside the app, so it works without the internet.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .page()
        }
        .background(Theme.background)
        .navigationTitle("Privacy")
        .navigationBarTitleDisplayMode(.inline)
    }
}
