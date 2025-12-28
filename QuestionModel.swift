import Foundation

struct Question {
    let questionText: String
    let answers: [String]
    let correctAnswerIndex: Int
}

class QuestionBank {
    static let questions: [Question] = [
        // Japanese Hiragana Questions
        Question(
            questionText: "Which hiragana character represents 'KA'?",
            answers: ["か", "き", "く", "け"],
            correctAnswerIndex: 0
        ),
        Question(
            questionText: "Which hiragana character represents 'SU'?",
            answers: ["さ", "し", "す", "せ"],
            correctAnswerIndex: 2
        ),
        Question(
            questionText: "Which hiragana character represents 'NE'?",
            answers: ["な", "に", "ぬ", "ね"],
            correctAnswerIndex: 3
        ),
        Question(
            questionText: "Which hiragana character represents 'TA'?",
            answers: ["た", "ち", "つ", "て"],
            correctAnswerIndex: 0
        ),
        Question(
            questionText: "Which hiragana character represents 'HI'?",
            answers: ["は", "ひ", "ふ", "へ"],
            correctAnswerIndex: 1
        ),

        // Python Logic Questions
        Question(
            questionText: "Which syntax creates a list in Python?",
            answers: ["(1, 2, 3)", "[1, 2, 3]", "{1, 2, 3}", "<1, 2, 3>"],
            correctAnswerIndex: 1
        ),
        Question(
            questionText: "How do you define a function in Python?",
            answers: ["function myFunc():", "def myFunc():", "func myFunc():", "define myFunc():"],
            correctAnswerIndex: 1
        ),
        Question(
            questionText: "Which is the correct Python comparison operator?",
            answers: ["=", "==", "===", "eq"],
            correctAnswerIndex: 1
        ),
        Question(
            questionText: "How do you start a for loop in Python?",
            answers: ["for (i in range):", "for i in range():", "foreach i in range:", "loop i in range():"],
            correctAnswerIndex: 1
        ),
        Question(
            questionText: "Which creates a dictionary in Python?",
            answers: ["['key': 'value']", "('key': 'value')", "{'key': 'value'}", "<'key': 'value'>"],
            correctAnswerIndex: 2
        )
    ]
}

class QuestionViewModel: ObservableObject {
    @Published var currentQuestion: Question
    @Published var questionsAnswered: Int = 0
    @Published var showFeedback: String = ""

    private var usedIndices: Set<Int> = []

    init() {
        self.currentQuestion = QuestionBank.questions[0]
        loadRandomQuestion()
    }

    func loadRandomQuestion() {
        var availableIndices = Set(0..<QuestionBank.questions.count)
        availableIndices.subtract(usedIndices)

        if availableIndices.isEmpty {
            usedIndices.removeAll()
            availableIndices = Set(0..<QuestionBank.questions.count)
        }

        let randomIndex = availableIndices.randomElement()!
        usedIndices.insert(randomIndex)
        currentQuestion = QuestionBank.questions[randomIndex]
        showFeedback = ""
    }

    func checkAnswer(selectedIndex: Int) -> Bool {
        let isCorrect = selectedIndex == currentQuestion.correctAnswerIndex

        if isCorrect {
            questionsAnswered += 1
            showFeedback = "✓ CORRECT"
        } else {
            showFeedback = "✗ INCORRECT"
        }

        return isCorrect
    }

    func reset() {
        questionsAnswered = 0
        usedIndices.removeAll()
        loadRandomQuestion()
    }
}
