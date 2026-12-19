import Foundation
import SwiftUI

enum AnswerFeedbackState: Equatable {
    case answering
    case correct
    case wrong(userAnswer: String)
}

struct SessionResultSummary {
    let correctCount: Int
    let totalCount: Int
    let bestCombo: Int
    let stars: Int
    let coinsEarned: Int
    let xpEarned: Int
    let berryEarned: Bool
    let isNewSpeedRecord: Bool
    let outOfHearts: Bool
}

@MainActor
final class QuizSessionViewModel: ObservableObject {
    let mode: QuizSessionMode
    private unowned let store: AppStore

    @Published var questions: [MathQuestion] = []
    @Published var currentIndex: Int = 0
    @Published var inputText: String = ""
    @Published var selectedOption: String? = nil
    @Published var feedback: AnswerFeedbackState = .answering
    @Published var showHint: Bool = false

    @Published var correctCount: Int = 0
    @Published var answeredCount: Int = 0
    @Published var combo: Int = 0
    @Published var maxCombo: Int = 0

    @Published var secondsRemaining: Int = 60
    @Published var summary: SessionResultSummary? = nil

    private var timerTask: Task<Void, Never>?

    init(mode: QuizSessionMode, store: AppStore) {
        self.mode = mode
        self.store = store
        loadInitialQuestions()
        if mode.isTimed {
            startSpeedTimer()
        }
    }

    deinit {
        timerTask?.cancel()
    }

    var currentQuestion: MathQuestion? {
        guard currentIndex < questions.count else { return nil }
        return questions[currentIndex]
    }

    var progressFraction: Double {
        if mode.isTimed {
            return Double(secondsRemaining) / 60.0
        }
        guard !questions.isEmpty else { return 0 }
        let completed = feedback == .answering ? currentIndex : currentIndex + 1
        return min(1.0, Double(completed) / Double(questions.count))
    }

    var canSubmit: Bool {
        guard feedback == .answering, let q = currentQuestion else { return false }
        switch q.inputMode {
        case .numericKeypad:
            return !inputText.isEmpty
        case .multipleChoice, .comparison:
            return selectedOption != nil
        }
    }

    private func loadInitialQuestions() {
        switch mode {
        case .stage(let stage):
            questions = QuestionGenerator.generateQuestions(for: stage)
        case .speedDrill(let grade):
            questions = (0..<40).map { _ in QuestionGenerator.generateSpeedQuestion(for: grade) }
            secondsRemaining = 60
        case .mistakeCamp:
            let wrong = store.profile.wrongQuestions.prefix(10).map { $0.question }
            questions = Array(wrong)
        case .unitPractice(let unit):
            questions = QuestionGenerator.generateUnitPractice(for: unit, count: 8)
        }
    }

    private func startSpeedTimer() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while let self = self, !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled else { break }
                if self.summary != nil { break }
                if self.secondsRemaining > 0 {
                    self.secondsRemaining -= 1
                }
                if self.secondsRemaining == 0 {
                    self.finishSession(outOfHearts: false)
                    break
                }
            }
        }
    }

    // MARK: - User Input

    func appendKey(_ key: String) {
        guard feedback == .answering, let q = currentQuestion else { return }
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()

        if key == "DEL" {
            if !inputText.isEmpty { inputText.removeLast() }
            return
        }
        if key == "CLR" {
            inputText = ""
            return
        }
        if key == "." && (!q.allowDecimal || inputText.contains(".")) { return }
        if key == "/" && (!q.allowFraction || inputText.contains("/")) { return }
        if inputText.count >= 8 { return }
        if key == "." && inputText.isEmpty {
            inputText = "0."
        } else {
            inputText.append(key)
        }
    }

    func pickOption(_ option: String) {
        guard feedback == .answering else { return }
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        selectedOption = option
        if mode.isTimed {
            submitCurrentAnswer()
        }
    }

    func toggleHint() {
        SoundManager.shared.playTap()
        HapticsManager.shared.tap()
        showHint.toggle()
    }

    func submitCurrentAnswer() {
        guard feedback == .answering, let q = currentQuestion else { return }
        let rawAnswer: String
        switch q.inputMode {
        case .numericKeypad:
            rawAnswer = inputText
        case .multipleChoice, .comparison:
            rawAnswer = selectedOption ?? ""
        }
        guard !rawAnswer.isEmpty else { return }

        let isCorrect = q.matches(rawAnswer)
        answeredCount += 1

        if isCorrect {
            correctCount += 1
            combo += 1
            maxCombo = max(maxCombo, combo)
            SoundManager.shared.playCorrect(combo: combo)
            HapticsManager.shared.success()
            feedback = .correct

            store.recordAnswer(
                question: q,
                userAnswer: rawAnswer,
                isCorrect: true,
                currentCombo: combo,
                usesHearts: mode.usesHearts
            )

            if case .mistakeCamp = mode {
                store.resolveMistake(questionId: q.id)
            }

            // Speed drill auto-advances swiftly on correct answers
            if mode.isTimed {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) { [weak self] in
                    self?.advanceToNext()
                }
            }
        } else {
            combo = 0
            SoundManager.shared.playWrong()
            HapticsManager.shared.error()
            feedback = .wrong(userAnswer: rawAnswer)

            store.recordAnswer(
                question: q,
                userAnswer: rawAnswer,
                isCorrect: false,
                currentCombo: 0,
                usesHearts: mode.usesHearts
            )

            if mode.isTimed {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) { [weak self] in
                    self?.advanceToNext()
                }
            }
        }
    }

    func advanceToNext() {
        guard summary == nil else { return }

        if mode.usesHearts && store.profile.hearts <= 0 {
            finishSession(outOfHearts: true)
            return
        }

        if mode.isTimed {
            if currentIndex + 1 >= questions.count, case .speedDrill(let grade) = mode {
                questions.append(QuestionGenerator.generateSpeedQuestion(for: grade))
            }
            currentIndex += 1
            resetQuestionInput()
            return
        }

        if currentIndex + 1 >= questions.count {
            finishSession(outOfHearts: false)
        } else {
            currentIndex += 1
            resetQuestionInput()
        }
    }

    private func resetQuestionInput() {
        inputText = ""
        selectedOption = nil
        feedback = .answering
        showHint = false
    }

    func endEarly() {
        timerTask?.cancel()
    }

    private func finishSession(outOfHearts: Bool) {
        timerTask?.cancel()

        switch mode {
        case .stage(let stage):
            if outOfHearts {
                summary = SessionResultSummary(
                    correctCount: correctCount,
                    totalCount: questions.count,
                    bestCombo: maxCombo,
                    stars: 0,
                    coinsEarned: 0,
                    xpEarned: 0,
                    berryEarned: false,
                    isNewSpeedRecord: false,
                    outOfHearts: true
                )
            } else {
                let res = store.finishStage(stage, correctCount: correctCount, totalCount: questions.count)
                if res.stars > 0 { SoundManager.shared.playVictory() }
                summary = SessionResultSummary(
                    correctCount: correctCount,
                    totalCount: questions.count,
                    bestCombo: maxCombo,
                    stars: res.stars,
                    coinsEarned: res.coinsEarned,
                    xpEarned: res.xpEarned,
                    berryEarned: res.berryEarned,
                    isNewSpeedRecord: false,
                    outOfHearts: false
                )
            }

        case .speedDrill:
            let res = store.finishSpeedDrill(score: correctCount)
            SoundManager.shared.playVictory()
            summary = SessionResultSummary(
                correctCount: correctCount,
                totalCount: max(answeredCount, 1),
                bestCombo: maxCombo,
                stars: correctCount >= 18 ? 3 : (correctCount >= 10 ? 2 : 1),
                coinsEarned: res.coinsEarned,
                xpEarned: res.xpEarned,
                berryEarned: correctCount >= 15,
                isNewSpeedRecord: res.isNewRecord,
                outOfHearts: false
            )

        case .mistakeCamp:
            SoundManager.shared.playVictory()
            summary = SessionResultSummary(
                correctCount: correctCount,
                totalCount: max(questions.count, 1),
                bestCombo: maxCombo,
                stars: correctCount == questions.count ? 3 : 2,
                coinsEarned: correctCount * 8,
                xpEarned: correctCount * 12,
                berryEarned: correctCount >= 3,
                isNewSpeedRecord: false,
                outOfHearts: false
            )

        case .unitPractice:
            let res = store.finishUnitPractice(correctCount: correctCount)
            SoundManager.shared.playVictory()
            summary = SessionResultSummary(
                correctCount: correctCount,
                totalCount: max(questions.count, 1),
                bestCombo: maxCombo,
                stars: correctCount >= 7 ? 3 : (correctCount >= 5 ? 2 : 1),
                coinsEarned: res.coinsEarned,
                xpEarned: res.xpEarned,
                berryEarned: correctCount >= 7,
                isNewSpeedRecord: false,
                outOfHearts: false
            )
        }
    }
}
