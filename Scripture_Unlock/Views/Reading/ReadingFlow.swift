import SwiftData
import SwiftUI

/// Read, answer, done. The alarm and the Today screen both use this one flow.
struct ReadingFlow: View {
    enum Stage { case reading, questions, done }

    let reading: Reading
    var isAlarm = false
    var onTouch: () -> Void = {}
    let onClose: () -> Void

    @Environment(\.modelContext) private var context
    @State private var stage: Stage
    @State private var round: QuestionRound
    private let sections: [(heading: String?, verses: [Bible.Verse])]

    init(reading: Reading, questionCount: Int, isAlarm: Bool = false, stage: Stage = .reading,
         onTouch: @escaping () -> Void = {}, onClose: @escaping () -> Void) {
        self.reading = reading
        self.isAlarm = isAlarm
        self.onTouch = onTouch
        self.onClose = onClose
        _stage = State(initialValue: stage)
        let sections = reading.sections()
        self.sections = sections
        // Plan days have no written questions, so they get missing-word questions from what was read.
        let questions = reading.questions.isEmpty
            ? MissingWord.questions(from: sections.flatMap(\.verses), count: questionCount)
            : reading.questions
        _round = State(initialValue: QuestionRound(questions: questions, count: questionCount))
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
            case .reading: readingPage
            case .questions: questions
            case .done: done
            }
        }
        .page()
        .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in onTouch() })
        .animation(.default, value: stage)
    }

    private var readingPage: some View {
        page(title: reading.title, subtitle: "\(reading.detail) (\(Bible.Translation.current.shortName))") {
            VStack(alignment: .leading, spacing: 28) {
                ForEach(sections.indices, id: \.self) { index in
                    VStack(alignment: .leading, spacing: 14) {
                        if let heading = sections[index].heading {
                            Text(heading).font(.title2.bold()).fontDesign(.serif).foregroundStyle(Theme.goldText)
                                .accessibilityAddTraits(.isHeader)
                        }
                        VerseText(verses: sections[index].verses)
                    }
                }
            }
        } button: {
            MainButton(title: "I've read it") {
                // A very short reading may give no missing-word question; then reading is enough.
                if round.isFinished { finish() } else { stage = .questions }
            }
        }
    }

    @ViewBuilder
    private var questions: some View {
        if let missed = round.missed {
            page(title: "Look again", subtitle: missed.quote == nil ? missed.prompt : "The missing word was \u{201C}\(missed.answer)\u{201D}.") {
                VerseText(verses: nearby(missed), highlight: missed.verse)
            } button: {
                MainButton(title: "Continue") { round.continueAfterMiss() }
            }
        } else if let asked = round.current {
            page(title: asked.question.prompt, subtitle: "\(round.correct + 1) of \(round.total)") {
                VStack(spacing: 12) {
                    if let quote = asked.question.quote {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(Bible.shared.reference(book: asked.question.book ?? 1, chapter: asked.question.chapter ?? 1,
                                                        first: asked.question.verse))
                                .font(.subheadline.weight(.semibold)).foregroundStyle(Theme.goldText)
                            Text(quote).verseStyle()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.bottom, 8)
                    }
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
            Text("You read \(reading.reference).").foregroundStyle(.secondary)
            Spacer()
            MainButton(title: "Done", action: onClose)
        }
        .multilineTextAlignment(.center)
        .padding(20)
    }

    private func finish() {
        StreakEntry.markRead(attempts: round.attempts, correct: round.correct, in: context)
        if let plan = reading.plan, let day = reading.day { plan.markRead(day: day) }
        stage = .done
    }

    /// The verse that answers a missed question and the ones either side of it.
    private func nearby(_ question: Passage.Question) -> [Bible.Verse] {
        let book = question.book ?? reading.parts[0].book
        let chapter = question.chapter ?? reading.parts[0].chapter
        return sections.flatMap(\.verses).filter { $0.book == book && $0.chapter == chapter && abs($0.number - question.verse) <= 1 }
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
