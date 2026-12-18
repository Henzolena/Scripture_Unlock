import SwiftData
import SwiftUI

/// Read, answer, done. The alarm and the Today screen both use this one flow.
struct ReadingFlow: View {
    enum Stage { case reading, questions, done }

    let passage: Passage
    var isAlarm = false
    var onTouch: () -> Void = {}
    let onClose: () -> Void

    @Environment(\.modelContext) private var context
    @State private var stage: Stage
    @State private var round: QuestionRound
    private let verses: [Bible.Verse]

    init(passage: Passage, questionCount: Int, isAlarm: Bool = false, stage: Stage = .reading,
         onTouch: @escaping () -> Void = {}, onClose: @escaping () -> Void) {
        self.passage = passage
        self.isAlarm = isAlarm
        self.onTouch = onTouch
        self.onClose = onClose
        _stage = State(initialValue: stage)
        _round = State(initialValue: QuestionRound(passage: passage, count: questionCount))
        verses = Bible.shared.verses(of: passage)
    }

    var body: some View {
        VStack(spacing: 0) {
            if !isAlarm && stage != .done {
                HStack {
                    Spacer()
                    Button("Close", systemImage: "xmark", action: onClose)
                        .labelStyle(.iconOnly).font(.headline).frame(width: 44, height: 44)
                }
                .padding(.horizontal, 12)
            }
            switch stage {
            case .reading: reading
            case .questions: questions
            case .done: done
            }
        }
        .page()
        .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in onTouch() })
        .animation(.default, value: stage)
    }

    private var reading: some View {
        page(title: passage.title, subtitle: "\(Bible.shared.reference(passage)) (\(Bible.Translation.current.shortName))") {
            VerseText(verses: verses)
        } button: {
            MainButton(title: "I've read it") { stage = .questions }
        }
    }

    @ViewBuilder
    private var questions: some View {
        if let missed = round.missed {
            page(title: "Look again", subtitle: missed.prompt) {
                VerseText(verses: verses.filter { abs($0.number - missed.verse) <= 1 }, highlight: missed.verse)
            } button: {
                MainButton(title: "Continue") { round.continueAfterMiss() }
            }
        } else if let asked = round.current {
            page(title: asked.question.prompt, subtitle: "\(round.correct + 1) of \(round.total)") {
                VStack(spacing: 12) {
                    ForEach(asked.choices, id: \.self) { choice in
                        Button {
                            let right = round.answer(choice)
                            UINotificationFeedbackGenerator().notificationOccurred(right ? .success : .warning)
                            if round.isFinished { finish() }
                        } label: {
                            Text(choice).font(.title3).multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
                                .card()
                        }
                        .buttonStyle(.plain)
                    }
                }
            } button: { EmptyView() }
        }
    }

    private var done: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark.circle.fill").font(.system(size: 72)).foregroundStyle(Theme.goldText)
                .accessibilityHidden(true)
            Text(isAlarm ? "Have a good day" : "Well done").font(.largeTitle.bold()).fontDesign(.serif)
            Text("You read \(Bible.shared.reference(passage)).").foregroundStyle(.secondary)
            Spacer()
            MainButton(title: "Done", action: onClose)
        }
        .multilineTextAlignment(.center)
        .padding(20)
    }

    private func finish() {
        StreakEntry.markRead(attempts: round.attempts, correct: round.correct, in: context)
        stage = .done
    }

    private func page<Content: View, Action: View>(
        title: String, subtitle: String,
        @ViewBuilder content: () -> Content, @ViewBuilder button: () -> Action
    ) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(subtitle).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.goldText)
                        Text(title).font(.title.bold()).fontDesign(.serif).accessibilityAddTraits(.isHeader)
                    }
                    content()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .scrollIndicatorsFlash(onAppear: true)
            button().padding(20)
        }
    }
}
