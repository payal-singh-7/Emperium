import SwiftUI

// MARK: - Quiz Screen (Imperial Challenge)
struct QuizScreen: View {
    let king: King
    @StateObject private var viewModel: QuizViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResult = false
    
    init(king: King) {
        self.king = king
        _viewModel = StateObject(wrappedValue: QuizViewModel(king: king))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Progress bar
            progressBar
            
            ScrollView {
                VStack(spacing: 24) {
                    // Question counter with crown
                    HStack(spacing: 6) {
                        Image(systemName: "crown.fill")
                            .font(.caption)
                            .foregroundStyle(.kingGold)
                        
                        Text("Challenge \(viewModel.currentQuestionIndex + 1) of \(viewModel.totalQuestions)")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    
                    if let question = viewModel.currentQuestion {
                        // Question text
                        Text(question.question)
                            .font(.title3.bold())
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        // Answer options
                        VStack(spacing: 12) {
                            ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                                answerButton(index: index, text: option)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Next button
                        if viewModel.isAnswered {
                            Button {
                                if viewModel.currentQuestionIndex + 1 < viewModel.totalQuestions {
                                    withAnimation(.easeInOut(duration: 0.3)) {
                                        viewModel.moveToNextQuestion()
                                    }
                                } else {
                                    viewModel.moveToNextQuestion()
                                    showResult = true
                                }
                            } label: {
                                Text(viewModel.currentQuestionIndex + 1 < viewModel.totalQuestions ? "Next Challenge" : "See Results")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(RoyalGradient.gold)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(RoyalButtonStyle(isPrimary: true))
                            .padding(.horizontal)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
                .padding(.vertical, 24)
            }
        }
        .navigationTitle("Imperial Challenge")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close") {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .principal) {
                HStack(spacing: 4) {
                    Image(systemName: "crown.fill")
                        .font(.caption)
                        .foregroundStyle(.kingGold)
                    Text("Imperial Challenge")
                        .font(.headline)
                }
            }
        }
        .fullScreenCover(isPresented: $showResult) {
            NavigationStack {
                ResultScreen(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - Progress Bar
    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.kingGold.opacity(0.1))
                
                Rectangle()
                    .fill(RoyalGradient.goldLight)
                    .frame(width: geometry.size.width * viewModel.progress)
                    .animation(.easeInOut(duration: 0.3), value: viewModel.progress)
            }
        }
        .frame(height: 4)
    }
    
    // MARK: - Answer Button
    private func answerButton(index: Int, text: String) -> some View {
        Button {
            guard !viewModel.isAnswered else { return }
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectAnswer(index)
            }
        } label: {
            HStack(spacing: 14) {
                // Option letter
                Text(["A", "B", "C", "D"][index])
                    .font(.subheadline.bold())
                    .foregroundStyle(answerLetterColor(for: index))
                    .frame(width: 32, height: 32)
                    .background(answerLetterBackground(for: index))
                    .clipShape(Circle())
                
                Text(text)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                // Feedback icon
                if viewModel.isAnswered {
                    if viewModel.isCorrectAnswer(index) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(.kingGold)
                            .transition(.scale.combined(with: .opacity))
                    } else if index == viewModel.selectedAnswerIndex {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.red)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .padding()
            .background(viewModel.answerColor(for: index))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(viewModel.answerBorderColor(for: index), lineWidth: 2)
            )
        }
        .disabled(viewModel.isAnswered)
        .accessibilityLabel("Option \(["A", "B", "C", "D"][index]): \(text)")
    }
    
    private func answerLetterColor(for index: Int) -> Color {
        if viewModel.isAnswered && viewModel.isCorrectAnswer(index) {
            return .white
        }
        if viewModel.isAnswered && index == viewModel.selectedAnswerIndex {
            return .white
        }
        return .kingGold
    }
    
    private func answerLetterBackground(for index: Int) -> Color {
        if viewModel.isAnswered && viewModel.isCorrectAnswer(index) {
            return .kingGold
        }
        if viewModel.isAnswered && index == viewModel.selectedAnswerIndex && !viewModel.isCorrectAnswer(index) {
            return .red
        }
        return .kingGold.opacity(0.12)
    }
}
