import Foundation
import Observation

/// Asks a reading's questions until each has been answered correctly.
///
/// A missed question shows the verse that answers it, then comes back at the end with its
/// choices in a new order. It can never run out, so nobody gets stuck.
@Observable
final class QuestionRound {
    struct Asked: Equatable {
        let question: Passage.Question
        let choices: [String]
    }

    private(set) var current: Asked?
    /// The question just missed, until the reader has seen the answer.
    private(set) var missed: Passage.Question?
    private(set) var attempts = 0
    private(set) var correct = 0
    let total: Int
    private var waiting: [Passage.Question]

    convenience init(passage: Passage, count: Int) {
        self.init(questions: passage.questions, count: count)
    }

    init(questions: [Passage.Question], count: Int) {
        let chosen = Array(questions.shuffled().prefix(max(1, count)))
        total = chosen.count
        waiting = chosen
        next()
    }

    var isFinished: Bool { current == nil && missed == nil }

    @discardableResult
    func answer(_ choice: String) -> Bool {
        guard let asked = current else { return false }
        attempts += 1
        guard choice == asked.question.answer else {
            missed = asked.question
            waiting.append(asked.question)
            current = nil
            return false
        }
        correct += 1
        next()
        return true
    }

    func continueAfterMiss() {
        missed = nil
        next()
    }

    private func next() {
        current = waiting.isEmpty ? nil : {
            let question = waiting.removeFirst()
            return Asked(question: question, choices: (question.wrong + [question.answer]).shuffled())
        }()
    }
}
