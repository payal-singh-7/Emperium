import SwiftUI

// MARK: - Dashboard Screen (Imperial Archive)
struct DashboardScreen: View {
    @StateObject private var viewModel = DashboardViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Overall progress
                    overallProgressSection
                    
                    // Stats grid
                    statsGrid
                    
                    // Achievements
                    achievementsSection
                }
                .padding()
            }
            .navigationTitle("Imperial Archive")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                viewModel.refresh()
            }
        }
    }
    
    // MARK: - Overall Progress
    private var overallProgressSection: some View {
        VStack(spacing: 16) {
            ZStack {
                CircularProgressView(
                    progress: viewModel.achievementProgress,
                    lineWidth: 16,
                    size: 140
                )
                
                if viewModel.achievementProgress >= 1.0 {
                    Image(systemName: "crown.fill")
                        .font(.title)
                        .foregroundStyle(.kingGold)
                        .offset(y: -70)
                }
            }
            
            Text("\(viewModel.unlockedCount) of \(viewModel.totalAchievements) Achievements")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .cardStyle()
    }
    
    // MARK: - Stats Grid
    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            statCard(
                icon: "crown.fill",
                value: "\(viewModel.userProgress.totalPoints)",
                label: "Points",
                color: .kingGold
            )
            
            statCard(
                icon: "shield.fill",
                value: "\(viewModel.kingsExploredCount)",
                label: "Kings",
                color: .imperialBlue
            )
            
            statCard(
                icon: "star.fill",
                value: "\(viewModel.quizzesCompletedCount)",
                label: "Challenges",
                color: .kingGoldDark
            )
        }
    }
    
    private func statCard(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            
            Text(value)
                .font(.title2.bold())
                .foregroundStyle(.primary)
            
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .cardStyle()
    }
    
    // MARK: - Achievements
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Achievements", systemImage: "trophy.fill")
                .font(.headline)
                .foregroundStyle(.kingGold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(viewModel.achievements) { achievement in
                    AchievementBadge(achievement: achievement)
                }
            }
        }
    }
}

#Preview {
    DashboardScreen()
}
