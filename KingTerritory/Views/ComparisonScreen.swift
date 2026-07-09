import SwiftUI

// MARK: - Comparison Screen
struct ComparisonScreen: View {
    let primaryKing: King
    @State private var selectedKing: King? = nil
    @State private var allKings: [King] = []
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // King selector
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Compare With", systemImage: "arrow.left.arrow.right")
                            .font(.headline)
                            .foregroundStyle(.kingGold)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(allKings.filter { $0.id != primaryKing.id }) { king in
                                    Button {
                                        withAnimation(.easeInOut) {
                                            selectedKing = king
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            ZStack {
                                                Circle()
                                                    .fill(
                                                        selectedKing?.id == king.id
                                                        ? RoyalGradient.gold
                                                        : LinearGradient(colors: [.gray.opacity(0.2), .gray.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                                    )
                                                    .frame(width: 50, height: 50)
                                                
                                                Image(systemName: king.name.kingSymbolName)
                                                    .foregroundStyle(selectedKing?.id == king.id ? .white : .primary)
                                            }
                                            
                                            Text(king.name.components(separatedBy: " ").first ?? king.name)
                                                .font(.caption2)
                                                .foregroundStyle(.primary)
                                                .lineLimit(1)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .cardStyle()
                    
                    // Comparison table
                    if let second = selectedKing {
                        comparisonContent(king1: primaryKing, king2: second)
                    } else {
                        ContentUnavailableView(
                            "Select a King",
                            systemImage: "crown",
                            description: Text("Choose a king above to compare with \(primaryKing.name)")
                        )
                        .padding(.top, 40)
                    }
                }
                .padding()
            }
            .navigationTitle("Compare Empires")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                allKings = DataLoader.loadKings()
            }
        }
    }
    
    // MARK: - Comparison Content
    @ViewBuilder
    private func comparisonContent(king1: King, king2: King) -> some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                kingHeader(king: king1)
                
                Image(systemName: "arrow.left.arrow.right")
                    .font(.title3)
                    .foregroundStyle(.kingGold)
                
                kingHeader(king: king2)
            }
            .padding()
            .cardStyle()
            
            // Stat comparison cards
            comparisonRow(title: "Dynasty", value1: king1.dynasty, value2: king2.dynasty)
            comparisonRow(title: "Continent", value1: king1.continent, value2: king2.continent)
            comparisonRow(title: "Reign", value1: "\(king1.reignStart)–\(king1.reignEnd)", value2: "\(king2.reignStart)–\(king2.reignEnd)")
            comparisonRow(title: "Duration", value1: "\(king1.reignEnd - king1.reignStart) yrs", value2: "\(king2.reignEnd - king2.reignStart) yrs")
            
            // Peak territory
            if let peak1 = king1.territoryData.max(by: { $0.estimatedAreaSqKm < $1.estimatedAreaSqKm }),
               let peak2 = king2.territoryData.max(by: { $0.estimatedAreaSqKm < $1.estimatedAreaSqKm }) {
                let formatter = NumberFormatter()
                let _ = (formatter.numberStyle = .decimal)
                comparisonRow(
                    title: "Peak Territory",
                    value1: "\(formatter.string(from: NSNumber(value: peak1.estimatedAreaSqKm)) ?? "N/A") km²",
                    value2: "\(formatter.string(from: NSNumber(value: peak2.estimatedAreaSqKm)) ?? "N/A") km²"
                )
                
                comparisonRow(title: "Peak Capital", value1: peak1.capitalCity, value2: peak2.capitalCity)
            }
        }
    }
    
    private func kingHeader(king: King) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(RoyalGradient.gold)
                    .frame(width: 44, height: 44)
                
                Image(systemName: king.name.kingSymbolName)
                    .foregroundStyle(.white)
            }
            
            Text(king.name)
                .font(.caption.bold())
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func comparisonRow(title: String, value1: String, value2: String) -> some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.kingGold)
            
            HStack {
                Text(value1)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                
                Divider()
                    .frame(height: 30)
                
                Text(value2)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .cardStyle()
    }
}
