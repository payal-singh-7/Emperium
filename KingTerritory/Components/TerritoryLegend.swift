import SwiftUI

// MARK: - Territory Legend
struct TerritoryLegend: View {
    let territories: [RegionPolygon]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Territory Legend", systemImage: "map")
                .font(.subheadline.bold())
                .foregroundStyle(.kingGold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(territories) { territory in
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(Color(hex: territory.colorHex).opacity(0.6))
                            .frame(width: 16, height: 16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .stroke(Color.kingGold.opacity(0.4), lineWidth: 0.5)
                            )
                        
                        Text(territory.name)
                            .font(.caption)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                        
                        Spacer()
                    }
                }
            }
        }
        .padding()
        .cardStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Territory legend showing \(territories.count) regions")
    }
}
