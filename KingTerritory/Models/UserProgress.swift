import Foundation

// MARK: - User Progress
class UserProgress: ObservableObject, Codable {
    @Published var totalPoints: Int
    @Published var kingsExplored: Set<String>
    @Published var quizzesCompleted: Set<String>
    @Published var correctAnswersTotal: Int
    @Published var highScores: [String: Int] // kingId: highScore
    @Published var continentsExplored: Set<String>
    @Published var perfectScores: Int
    @Published var yearsViewed: Set<String> // "kingId_year" format
    
    enum CodingKeys: String, CodingKey {
        case totalPoints, kingsExplored, quizzesCompleted, correctAnswersTotal
        case highScores, continentsExplored, perfectScores, yearsViewed
    }
    
    init() {
        self.totalPoints = 0
        self.kingsExplored = []
        self.quizzesCompleted = []
        self.correctAnswersTotal = 0
        self.highScores = [:]
        self.continentsExplored = []
        self.perfectScores = 0
        self.yearsViewed = []
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        totalPoints = try container.decode(Int.self, forKey: .totalPoints)
        kingsExplored = try container.decode(Set<String>.self, forKey: .kingsExplored)
        quizzesCompleted = try container.decode(Set<String>.self, forKey: .quizzesCompleted)
        correctAnswersTotal = try container.decode(Int.self, forKey: .correctAnswersTotal)
        highScores = try container.decode([String: Int].self, forKey: .highScores)
        continentsExplored = try container.decode(Set<String>.self, forKey: .continentsExplored)
        perfectScores = try container.decode(Int.self, forKey: .perfectScores)
        yearsViewed = (try? container.decode(Set<String>.self, forKey: .yearsViewed)) ?? []
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(totalPoints, forKey: .totalPoints)
        try container.encode(kingsExplored, forKey: .kingsExplored)
        try container.encode(quizzesCompleted, forKey: .quizzesCompleted)
        try container.encode(correctAnswersTotal, forKey: .correctAnswersTotal)
        try container.encode(highScores, forKey: .highScores)
        try container.encode(continentsExplored, forKey: .continentsExplored)
        try container.encode(perfectScores, forKey: .perfectScores)
        try container.encode(yearsViewed, forKey: .yearsViewed)
    }
    
    // MARK: - Persistence
    
    private static let userDefaultsKey = "userProgress"
    
    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.userDefaultsKey)
        }
    }
    
    static func load() -> UserProgress {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let progress = try? JSONDecoder().decode(UserProgress.self, from: data) else {
            return UserProgress()
        }
        return progress
    }
    
    // MARK: - Update Methods
    
    func addPoints(_ points: Int) {
        totalPoints += points
        save()
    }
    
    func markKingExplored(_ kingId: String, continent: String) {
        let isNew = !kingsExplored.contains(kingId)
        kingsExplored.insert(kingId)
        continentsExplored.insert(continent)
        if isNew {
            addPoints(10) // +10 for exploring a new ruler
        } else {
            save()
        }
    }
    
    func markYearViewed(kingId: String, year: Int) {
        let key = "\(kingId)_\(year)"
        let isNew = !yearsViewed.contains(key)
        yearsViewed.insert(key)
        if isNew {
            addPoints(5) // +5 for viewing a new year
        } else {
            save()
        }
    }
    
    func recordQuizCompletion(kingId: String, score: Int, totalQuestions: Int, correctAnswers: Int) {
        quizzesCompleted.insert(kingId)
        correctAnswersTotal += correctAnswers
        
        if score == totalQuestions {
            perfectScores += 1
        }
        
        let existingHigh = highScores[kingId] ?? 0
        if score > existingHigh {
            highScores[kingId] = score
        }
        
        let points = correctAnswers * 20
        addPoints(points)
    }
    
    func checkAchievements() -> [Achievement] {
        var achievements = Achievement.allAchievements
        
        // Territory Explorer - explore 3 kings
        if let idx = achievements.firstIndex(where: { $0.id == "territory_explorer" }) {
            achievements[idx].isUnlocked = kingsExplored.count >= achievements[idx].requirement
        }
        
        // Empire Master - score 100%
        if let idx = achievements.firstIndex(where: { $0.id == "empire_master" }) {
            achievements[idx].isUnlocked = perfectScores >= achievements[idx].requirement
        }
        
        // History Scholar - complete all quizzes
        if let idx = achievements.firstIndex(where: { $0.id == "history_scholar" }) {
            achievements[idx].isUnlocked = quizzesCompleted.count >= achievements[idx].requirement
        }
        
        // Imperial Scholar - 25 correct answers
        if let idx = achievements.firstIndex(where: { $0.id == "imperial_scholar" }) {
            achievements[idx].isUnlocked = correctAnswersTotal >= achievements[idx].requirement
        }
        
        // World Traveler - 3 continents
        if let idx = achievements.firstIndex(where: { $0.id == "world_traveler" }) {
            achievements[idx].isUnlocked = continentsExplored.count >= achievements[idx].requirement
        }
        
        // Timeline Traveler - view 10+ years
        if let idx = achievements.firstIndex(where: { $0.id == "timeline_traveler" }) {
            achievements[idx].isUnlocked = yearsViewed.count >= achievements[idx].requirement
        }
        
        return achievements
    }
}
