import Foundation
import CoreLocation

// MARK: - King Model
struct King: Identifiable, Codable {
    let id: String
    let name: String
    let title: String
    let dynasty: String
    let continent: String
    let reignStart: Int
    let reignEnd: Int
    let biography: String
    let imageName: String
    let territoryData: [TerritoryYearData]
    let quizQuestions: [QuizQuestion]
    
    var availableYears: [Int] {
        territoryData.map { $0.year }.sorted()
    }
    
    var shortDescription: String {
        "\(dynasty) • \(reignStart)–\(reignEnd)"
    }
}

// MARK: - Territory Year Data
struct TerritoryYearData: Identifiable, Codable {
    var id: Int { year }
    let year: Int
    let capitalCity: String
    let majorBattles: [String]
    let keyReforms: [String]
    let timelineEvents: [TimelineEvent]
    let territories: [RegionPolygon]
    let estimatedAreaSqKm: Double
}

// MARK: - Timeline Event
struct TimelineEvent: Identifiable, Codable {
    let id: String
    let year: Int
    let title: String
    let description: String
}

// MARK: - Region Polygon
struct RegionPolygon: Identifiable, Codable {
    let id: String
    let name: String
    let coordinates: [[Double]] // [latitude, longitude] pairs
    let colorHex: String
    
    var clLocationCoordinates: [CLLocationCoordinate2D] {
        coordinates.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
    }
}

// MARK: - Continent Filter
enum Continent: String, CaseIterable {
    case all = "All"
    case asia = "Asia"
    case europe = "Europe"
    case middleEast = "Middle East"
    case multiContinent = "Multi-Continent"
}
