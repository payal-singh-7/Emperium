import SwiftUI

// MARK: - Result Screen
struct ResultScreen: View {
    @ObservedObject var viewModel: QuizViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showAnimation = false
    @State private var navigateToDashboard = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                Spacer(minLength: 20)
                
                // Score circle with crown
                ZStack {
                    CircularProgressView(
                        progress: showAnimation ? viewModel.scorePercentage / 100 : 0,
                        lineWidth: 14,
                        size: 160,
                        showPercentage: false,
                        gradientColors: scoreColors
                    )
                    
                    VStack(spacing: 4) {
                        if viewModel.scorePercentage == 100 {
                            Image(systemName: "crown.fill")
                                .font(.title2)
                                .foregroundStyle(.kingGold)
                        }
                        
                        Text("\(viewModel.correctAnswers)")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                        
                        Text("of \(viewModel.totalQuestions)")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                
                // Motivational message
                Text(viewModel.motivationalMessage)
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                // Points earned
                HStack(spacing: 8) {
                    Image(systemName: "crown.fill")
                        .foregroundStyle(.kingGold)
                    
                    Text("+\(viewModel.pointsEarned) Points Earned")
                        .font(.headline)
                        .foregroundStyle(.kingGold)
                }
                .padding()
                .background(Color.kingGold.opacity(0.08))
                .clipShape(Capsule())
                
                // Answer review
                VStack(alignment: .leading, spacing: 12) {
                    Label("Answer Review", systemImage: "list.bullet")
                        .font(.headline)
                        .foregroundStyle(.kingGold)
                    
                    ForEach(Array(viewModel.questions.enumerated()), id: \.offset) { index, question in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: viewModel.answers[index] == question.correctAnswerIndex ? "crown.fill" : "xmark.circle.fill")
                                .foregroundStyle(viewModel.answers[index] == question.correctAnswerIndex ? .kingGold : .red)
                                .font(.body)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(question.question)
                                    .font(.subheadline)
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                                
                                Text("Correct: \(question.options[question.correctAnswerIndex])")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding()
                .cardStyle()
                .padding(.horizontal)
                
                // Action buttons
                VStack(spacing: 12) {
                    Button {
                        viewModel.resetQuiz()
                        dismiss()
                    } label: {
                        Label("Retry Challenge", systemImage: "arrow.counterclockwise")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(RoyalGradient.gold)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(RoyalButtonStyle(isPrimary: true))
                    
                    HStack(spacing: 12) {
                        Button {
                            dismiss()
                        } label: {
                            Label("Back", systemImage: "arrow.left")
                                .font(.subheadline.bold())
                                .foregroundStyle(.primary)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.backgroundSecondary)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        
                        Button {
                            navigateToDashboard = true
                        } label: {
                            Label("Archive", systemImage: "crown.fill")
                                .font(.subheadline.bold())
                                .foregroundStyle(.kingGold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.kingGold.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle("Results")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Done") {
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $navigateToDashboard) {
            DashboardScreen()
        }
        .onAppear {
            let progress = UserProgress.load()
            progress.recordQuizCompletion(
                kingId: viewModel.king.id,
                score: viewModel.correctAnswers,
                totalQuestions: viewModel.totalQuestions,
                correctAnswers: viewModel.correctAnswers
            )
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.easeInOut(duration: 1.2)) {
                    showAnimation = true
                }
            }
        }
    }
    
    private var scoreColors: [Color] {
        switch viewModel.scorePercentage {
        case 80...100:
            return [.kingGold, .kingGoldLight]
        case 60..<80:
            return [.kingGold, .kingGoldDark]
        case 40..<60:
            return [.orange, .yellow]
        default:
            return [.red, .orange]
        }
    }
}
