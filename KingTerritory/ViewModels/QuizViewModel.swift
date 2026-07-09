import SwiftUI

// MARK: - Quiz ViewModel
class QuizViewModel: ObservableObject {
    let king: King
    let questions: [QuizQuestion]
    
    @Published var currentQuestionIndex: Int = 0
    @Published var selectedAnswerIndex: Int? = nil
    @Published var isAnswered: Bool = false
    @Published var correctAnswers: Int = 0
    @Published var isQuizComplete: Bool = false
    @Published var answers: [Int?]
    
    init(king: King) {
        self.king = king
        let shuffledQuestions = Array(king.quizQuestions.shuffled().prefix(5))
        self.questions = shuffledQuestions
        self.answers = Array(repeating: nil, count: shuffledQuestions.count)
    }
    
    var totalQuestions: Int {
        questions.count
    }
    
    var currentQuestion: QuizQuestion? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(currentQuestionIndex) / Double(totalQuestions)
    }
    
    var scorePercentage: Double {
        guard totalQuestions > 0 else { return 0 }
        return Double(correctAnswers) / Double(totalQuestions) * 100
    }
    
    var pointsEarned: Int {
        correctAnswers * 20
    }
    
    var motivationalMessage: String {
        switch scorePercentage {
        case 100:
            return "🏆 Perfect Score! You're an Empire Master!"
        case 80..<100:
            return "🌟 Excellent! You really know your history!"
        case 60..<80:
            return "📚 Good job! Keep exploring to learn more!"
        case 40..<60:
            return "🔍 Not bad! Try exploring the territory maps for more insights."
        default:
            return "💪 Keep learning! Every great scholar starts somewhere."
        }
    }
    
    func selectAnswer(_ index: Int) {
        guard !isAnswered, let question = currentQuestion else { return }
        
        selectedAnswerIndex = index
        isAnswered = true
        answers[currentQuestionIndex] = index
        
        if index == question.correctAnswerIndex {
            correctAnswers += 1
            HapticManager.shared.correctAnswer()
        } else {
            HapticManager.shared.wrongAnswer()
        }
    }
    
    func moveToNextQuestion() {
        if currentQuestionIndex + 1 < totalQuestions {
            currentQuestionIndex += 1
            selectedAnswerIndex = nil
            isAnswered = false
        } else {
            isQuizComplete = true
        }
    }
    
    func isCorrectAnswer(_ index: Int) -> Bool {
        currentQuestion?.correctAnswerIndex == index
    }
    
    func answerColor(for index: Int) -> Color {
        guard isAnswered else { return Color.backgroundSecondary }
        
        if index == currentQuestion?.correctAnswerIndex {
            return .green.opacity(0.3)
        }
        if index == selectedAnswerIndex && index != currentQuestion?.correctAnswerIndex {
            return .red.opacity(0.3)
        }
        return Color.backgroundSecondary
    }
    
    func answerBorderColor(for index: Int) -> Color {
        guard isAnswered else {
            return index == selectedAnswerIndex ? .kingGold : .clear
        }
        
        if index == currentQuestion?.correctAnswerIndex {
            return .green
        }
        if index == selectedAnswerIndex && index != currentQuestion?.correctAnswerIndex {
            return .red
        }
        return .clear
    }
    
    func resetQuiz() {
        currentQuestionIndex = 0
        selectedAnswerIndex = nil
        isAnswered = false
        correctAnswers = 0
        isQuizComplete = false
        answers = Array(repeating: nil, count: totalQuestions)
    }
}
