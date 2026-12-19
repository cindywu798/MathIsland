import Foundation

enum QuestionInputMode: String, Codable, Hashable {
    case multipleChoice
    case numericKeypad
    case comparison
}

/// 数形结合可视化图解类型
enum VisualAid: Codable, Hashable {
    case tenFrame(a: Int, b: Int, isSubtraction: Bool)
    case clock(hour: Int, minute: Int)
    case fractionPie(numerator: Int, denominator: Int, secondNumerator: Int?, secondDenominator: Int?)
    case arrayGrid(rows: Int, cols: Int)
    case rectangle(width: Int, height: Int, unit: String, showArea: Bool)
    case triangleAngles(angleA: Int, angleB: Int, unknownLabel: String)
    case circle(value: Int, isDiameter: Bool, unit: String)
    case balanceScale(leftText: String, rightText: String)
}

struct MathQuestion: Identifiable, Codable, Hashable {
    let id: String
    let grade: GradeLevel
    let topic: UnitTopic
    let badge: String
    let prompt: String
    let expression: String?
    let inputMode: QuestionInputMode
    let options: [String]
    let correctAnswer: String
    let allowDecimal: Bool
    let allowFraction: Bool
    let hint: String
    let explanation: String
    let visualAid: VisualAid?

    init(
        id: String = UUID().uuidString,
        grade: GradeLevel,
        topic: UnitTopic,
        badge: String,
        prompt: String,
        expression: String? = nil,
        inputMode: QuestionInputMode,
        options: [String] = [],
        correctAnswer: String,
        allowDecimal: Bool = false,
        allowFraction: Bool = false,
        hint: String,
        explanation: String,
        visualAid: VisualAid? = nil
    ) {
        self.id = id
        self.grade = grade
        self.topic = topic
        self.badge = badge
        self.prompt = prompt
        self.expression = expression
        self.inputMode = inputMode
        self.options = options
        self.correctAnswer = correctAnswer
        self.allowDecimal = allowDecimal
        self.allowFraction = allowFraction
        self.hint = hint
        self.explanation = explanation
        self.visualAid = visualAid
    }

    func matches(_ candidate: String) -> Bool {
        let a = Self.normalize(candidate)
        let b = Self.normalize(correctAnswer)
        if a == b { return true }
        // Numeric equivalence for decimal answers like "2.50" == "2.5"
        if let da = Double(a), let db = Double(b), abs(da - db) < 1e-6 {
            return true
        }
        return false
    }

    static func normalize(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "：", with: ":")
            .replacingOccurrences(of: "。", with: ".")
    }
}

struct WrongQuestionRecord: Identifiable, Codable, Hashable {
    let id: String
    let question: MathQuestion
    var wrongAnswer: String
    var createdAt: Date
    var mistakeCount: Int
}

enum QuizSessionMode: Identifiable, Hashable {
    case stage(AdventureStage)
    case speedDrill(GradeLevel)
    case mistakeCamp
    case unitPractice(MathUnit)

    var id: String {
        switch self {
        case .stage(let stage): return "stage_\(stage.id)"
        case .speedDrill(let grade): return "speed_\(grade.rawValue)"
        case .mistakeCamp: return "mistake_camp"
        case .unitPractice(let unit): return "unit_\(unit.id)"
        }
    }

    var title: String {
        switch self {
        case .stage(let stage): return "\(stage.topic.title) · \(stage.title)"
        case .speedDrill(let grade): return "\(grade.title) · 60秒闪电口算"
        case .mistakeCamp: return "错题消除营"
        case .unitPractice(let unit): return "\(unit.title) · 自由专项"
        }
    }

    var isTimed: Bool {
        if case .speedDrill = self { return true }
        return false
    }

    var usesHearts: Bool {
        if case .stage = self { return true }
        return false
    }
}
