import SwiftUI

// MARK: - Home Screen
struct HomeScreen: View {
    @StateObject private var viewModel = KingListViewModel()
    @State private var showDashboard = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Continent filter chips
                    continentChips
                    
                    // King count
                    if !viewModel.filteredKings.isEmpty {
                        HStack {
                            Text("\(viewModel.filteredKings.count) Kingdoms")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                                .tracking(0.5)
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Royal card grid
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        ForEach(viewModel.filteredKings) { king in
                            NavigationLink(value: king) {
                                RoyalKingCard(king: king)
                            }
                            .buttonStyle(RoyalButtonStyle(isPrimary: false))
                        }
                    }
                    .padding(.horizontal, 16)
                    
                    if viewModel.filteredKings.isEmpty {
                        ContentUnavailableView(
                            "No Kingdoms Found",
                            systemImage: "crown",
                            description: Text("Try adjusting your search or filter.")
                        )
                        .padding(.top, 60)
                    }
                }
                .padding(.bottom, 32)
            }
            .background(Color.backgroundPrimary)
            .navigationTitle("Explore Kingdoms")
            .searchable(text: $viewModel.searchText, prompt: "Search kings, dynasties...")
            .navigationDestination(for: King.self) { king in
                KingDetailScreen(king: king)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showDashboard = true
                    } label: {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(.kingGold)
                    }
                    .accessibilityLabel("View Imperial Archive")
                }
            }
            .sheet(isPresented: $showDashboard) {
                DashboardScreen()
            }
        }
    }
    
    // MARK: - Continent Chips
    private var continentChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Continent.allCases, id: \.self) { continent in
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            viewModel.selectedContinent = continent
                        }
                        HapticManager.shared.selection()
                    } label: {
                        Text(continent.rawValue)
                            .highlightChip(isActive: viewModel.selectedContinent == continent)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }
}

// Make King conform to Hashable for NavigationLink
extension King: Hashable {
    static func == (lhs: King, rhs: King) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

#Preview {
    HomeScreen()
}
