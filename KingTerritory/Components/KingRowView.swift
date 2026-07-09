import SwiftUI

// MARK: - Royal King Card
struct RoyalKingCard: View {
    let king: King
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        VStack(spacing: 0) {
            // Gold gradient header with symbol
            ZStack {
                RoyalGradient.hero
                
                // Decorative circle
                Circle()
                    .fill(Color.kingGold.opacity(0.1))
                    .frame(width: 80, height: 80)
                    .offset(x: 30, y: -10)
                
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(Color.kingGold.opacity(0.2))
                            .frame(width: 52, height: 52)
                        
                        Image(systemName: king.name.kingSymbolName)
                            .font(.title2)
                            .foregroundStyle(.kingGoldLight)
                    }
                }
                .padding(.vertical, 16)
            }
            .frame(height: 90)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 18,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 18
                )
            )
            
            // Content
            VStack(spacing: 6) {
                Text(king.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                
                Text(king.dynasty)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.kingGold)
                    .lineLimit(1)
                
                Text("\(king.reignStart) – \(king.reignEnd)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 12)
        }
        .cardStyle()
        .tapScale()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(king.name), \(king.dynasty), reigned from \(king.reignStart) to \(king.reignEnd)")
    }
}
