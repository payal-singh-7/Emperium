import SwiftUI

// MARK: - Dashboard ViewModel
class DashboardViewModel: ObservableObject {
    @Published var userProgress: UserProgress
    @Published var achievements: [Achievement] = []
    
    init() {
        self.userProgress = UserProgress.load()
        self.achievements = userProgress.checkAchievements()
    }
    
    func refresh() {
        userProgress = UserProgress.load()
        achievements = userProgress.checkAchievements()
    }
    
    var unlockedCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    var totalAchievements: Int {
        achievements.count
    }
    
    var achievementProgress: Double {
        guard totalAchievements > 0 else { return 0 }
        return Double(unlockedCount) / Double(totalAchievements)
    }
    
    var kingsExploredCount: Int {
        userProgress.kingsExplored.count
    }
    
    var quizzesCompletedCount: Int {
        userProgress.quizzesCompleted.count
    }
}
