import SwiftUI

// MARK: - Territory ViewModel
class TerritoryViewModel: ObservableObject {
    let king: King
    @Published var selectedYearIndex: Int = 0
    @Published var sliderValue: Double = 0
    
    init(king: King, initialYearIndex: Int = 0) {
        self.king = king
        self.selectedYearIndex = initialYearIndex
        self.sliderValue = Double(initialYearIndex)
    }
    
    var availableYears: [Int] {
        king.availableYears
    }
    
    var maxSliderValue: Double {
        Double(max(0, availableYears.count - 1))
    }
    
    var selectedYear: Int {
        guard selectedYearIndex < availableYears.count else { return availableYears.first ?? 0 }
        return availableYears[selectedYearIndex]
    }
    
    var currentTerritoryData: TerritoryYearData? {
        king.territoryData.first { $0.year == selectedYear }
    }
    
    var currentPolygons: [RegionPolygon] {
        currentTerritoryData?.territories ?? []
    }
    
    var mapRegion: MapRegionData {
        guard let data = currentTerritoryData, !data.territories.isEmpty else {
            return MapRegionData(
                centerLat: 35,
                centerLon: 40,
                spanLat: 40,
                spanLon: 40
            )
        }
        
        let allCoords = data.territories.flatMap { $0.coordinates }
        let lats = allCoords.map { $0[0] }
        let lons = allCoords.map { $0[1] }
        
        let centerLat = (lats.min()! + lats.max()!) / 2
        let centerLon = (lons.min()! + lons.max()!) / 2
        let spanLat = (lats.max()! - lats.min()!) * 1.6
        let spanLon = (lons.max()! - lons.min()!) * 1.6
        
        return MapRegionData(
            centerLat: centerLat,
            centerLon: centerLon,
            spanLat: max(spanLat, 12),
            spanLon: max(spanLon, 12)
        )
    }
    
    func updateYear(from sliderValue: Double) {
        let index = Int(sliderValue.rounded())
        if index != selectedYearIndex && index >= 0 && index < availableYears.count {
            withAnimation(.easeInOut(duration: 0.5)) {
                selectedYearIndex = index
            }
            HapticManager.shared.yearChanged()
            
            // Track for gamification
            let progress = UserProgress.load()
            progress.markYearViewed(kingId: king.id, year: availableYears[index])
        }
    }
    
    var areaFormatted: String {
        guard let data = currentTerritoryData else { return "N/A" }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return "\(formatter.string(from: NSNumber(value: data.estimatedAreaSqKm)) ?? "N/A") km²"
    }
}
