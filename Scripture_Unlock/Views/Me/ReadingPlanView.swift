import SwiftUI

/// Choose what the alarm opens each day: the favourite passages, or a plan through whole books.
struct ReadingPlanView: View {
    @AppStorage(ReadingPlan.storageKey) private var plan = ReadingPlan.standard
    @State private var askToStartOver: ReadingPlan?
    /// Bumped after "Start over" so the progress lines are read again.
    @State private var refresh = 0

    var body: some View {
        List {
            Section {
                ForEach(ReadingPlan.allCases) { item in
                    Button { plan = item } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name).font(.headline)
                                Text(item.summary).font(.subheadline).foregroundStyle(.secondary)
                                if item != .favourites, item.daysRead() > 0 {
                                    Text("\(item.daysRead().formatted()) of \(item.dayCount.formatted()) days read")
                                        .font(.subheadline).foregroundStyle(Theme.goldText)
                                }
                            }
                            Spacer()
                            if item == plan {
                                Image(systemName: "checkmark").font(.headline).foregroundStyle(Theme.accent)
                                    .accessibilityHidden(true)
                            }
                        }
                        .padding(.vertical, 6)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(item == plan ? .isSelected : [])
                    .swipeActions {
                        if item != .favourites, item.daysRead() > 0 {
                            Button("Start over") { askToStartOver = item }.tint(.orange)
                        }
                    }
                }
            } footer: {
                Text("Plans remember where you are. A day you miss waits for you, so you never skip a chapter. Swipe a plan to start it over.")
            }
            .listRowBackground(Theme.card)
            .id(refresh)
        }
        .scrollContentBackground(.hidden)
        .readableList()
        .background(Theme.background)
        .navigationTitle("Daily reading")
        .confirmationDialog("Start \(askToStartOver?.name ?? "") from day 1?", isPresented: .init(
            get: { askToStartOver != nil }, set: { if !$0 { askToStartOver = nil } }), titleVisibility: .visible) {
            Button("Start over", role: .destructive) {
                askToStartOver?.startOver()
                refresh += 1
            }
        }
    }
}
