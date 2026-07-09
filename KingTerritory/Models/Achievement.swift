import Foundation

// MARK: - Achievement
struct Achievement: Identifiable, Codable {
    let id: String
    let name: String
    let description: String
    let iconName: String
    let requirement: Int
    var isUnlocked: Bool
    
    static let allAchievements: [Achievement] = [
        Achievement(
            id: "territory_explorer",
            name: "Territory Explorer",
            description: "Explore 3 kingdoms",
            iconName: "map.fill",
            requirement: 3,
            isUnlocked: false
        ),
        Achievement(
            id: "empire_master",
            name: "Empire Master",
            description: "Perfect score on any challenge",
            iconName: "crown.fill",
            requirement: 1,
            isUnlocked: false
        ),
        Achievement(
            id: "history_scholar",
            name: "History Scholar",
            description: "Complete all challenges",
            iconName: "book.fill",
            requirement: 5,
            isUnlocked: false
        ),
        Achievement(
            id: "imperial_scholar",
            name: "Imperial Scholar",
            description: "25 correct answers",
            iconName: "star.fill",
            requirement: 25,
            isUnlocked: false
        ),
        Achievement(
            id: "world_traveler",
            name: "World Traveler",
            description: "Explore 3 continents",
            iconName: "globe.americas.fill",
            requirement: 3,
            isUnlocked: false
        ),
        Achievement(
            id: "timeline_traveler",
            name: "Timeline Traveler",
            description: "View 10 different years",
            iconName: "clock.arrow.circlepath",
            requirement: 10,
            isUnlocked: false
        )
    ]
}
