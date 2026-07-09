import SwiftUI

// MARK: - King Detail ViewModel
class KingDetailViewModel: ObservableObject {
    let king: King
    @Published var selectedYearIndex: Int = 0
    
    init(king: King) {
        self.king = king
    }
    
    var availableYears: [Int] {
        king.availableYears
    }
    
    var selectedYear: Int {
        guard selectedYearIndex < availableYears.count else { return availableYears.first ?? 0 }
        return availableYears[selectedYearIndex]
    }
    
    var currentTerritoryData: TerritoryYearData? {
        king.territoryData.first { $0.year == selectedYear }
    }
    
    var territoryAreaFormatted: String {
        guard let data = currentTerritoryData else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return "\(formatter.string(from: NSNumber(value: data.estimatedAreaSqKm)) ?? "N/A") km²"
    }
}
