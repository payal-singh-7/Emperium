import SwiftUI

// MARK: - Achievement Badge
struct AchievementBadge: View {
    let achievement: Achievement
    @State private var appeared = false
    
    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        achievement.isUnlocked
                        ? RoyalGradient.gold
                        : LinearGradient(colors: [.gray.opacity(0.2), .gray.opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 56, height: 56)
                    .overlay(
                        Circle()
                            .stroke(achievement.isUnlocked ? Color.kingGold.opacity(0.4) : Color.clear, lineWidth: 1.5)
                    )
                
                Image(systemName: achievement.iconName)
                    .font(.title3)
                    .foregroundStyle(achievement.isUnlocked ? .white : .gray)
                
                if !achievement.isUnlocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.gray)
                        .offset(x: 18, y: 18)
                }
            }
            .scaleEffect(appeared ? 1.0 : 0.8)
            
            Text(achievement.name)
                .font(.caption.bold())
                .foregroundStyle(achievement.isUnlocked ? .primary : .secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .cardStyle()
        .opacity(achievement.isUnlocked ? 1.0 : 0.65)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1)) {
                appeared = true
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(achievement.name): \(achievement.description). \(achievement.isUnlocked ? "Unlocked" : "Locked")")
    }
}
