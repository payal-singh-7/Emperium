import SwiftUI

// MARK: - King List ViewModel
class KingListViewModel: ObservableObject {
    @Published var kings: [King] = []
    @Published var searchText: String = ""
    @Published var selectedContinent: Continent = .all
    
    init() {
        loadKings()
    }
    
    func loadKings() {
        kings = DataLoader.loadKings()
    }
    
    var filteredKings: [King] {
        var result = kings
        
        // Apply continent filter
        if selectedContinent != .all {
            result = result.filter { $0.continent == selectedContinent.rawValue }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.dynasty.localizedCaseInsensitiveContains(searchText) ||
                $0.title.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
}
