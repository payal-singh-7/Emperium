import SwiftUI

// MARK: - Splash Screen
struct SplashScreen: View {
    @State private var opacity: Double = 0
    @State private var scale: CGFloat = 0.8
    @State private var crownOffset: CGFloat = -20
    @State private var shimmerRotation: Double = 0
    
    var body: some View {
        ZStack {
            // Background gradient
            RoyalGradient.background
                .ignoresSafeArea()
            
            // Decorative background circles
            Circle()
                .fill(Color.kingGold.opacity(0.04))
                .frame(width: 400, height: 400)
                .offset(x: -100, y: -200)
                .blur(radius: 40)
            
            Circle()
                .fill(Color.kingGold.opacity(0.03))
                .frame(width: 300, height: 300)
                .offset(x: 120, y: 250)
                .blur(radius: 30)
            
            VStack(spacing: 28) {
                // Crown icon with shimmer ring
                ZStack {
                    // Outer shimmer ring
                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [
                                    .kingGold.opacity(0.0),
                                    .kingGold.opacity(0.4),
                                    .kingGoldLight.opacity(0.6),
                                    .kingGold.opacity(0.4),
                                    .kingGold.opacity(0.0)
                                ],
                                center: .center
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 130, height: 130)
                        .rotationEffect(.degrees(shimmerRotation))
                    
                    // Glow
                    Circle()
                        .fill(Color.kingGold.opacity(0.12))
                        .frame(width: 120, height: 120)
                        .blur(radius: 20)
                    
                    // Main circle
                    Circle()
                        .fill(RoyalGradient.gold)
                        .frame(width: 100, height: 100)
                        .shadow(color: .kingGold.opacity(0.35), radius: 24, y: 8)
                    
                    Image(systemName: "crown.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.white)
                        .offset(y: crownOffset)
                }
                
                VStack(spacing: 8) {
                    Text("Kingdom Territory")
                        .font(.system(size: 28, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                        .tracking(1.5)
                    
                    Text("Explorer")
                        .font(.system(size: 22, weight: .light, design: .serif))
                        .foregroundStyle(.kingGoldLight)
                        .tracking(3)
                    
                    // Decorative divider
                    HStack(spacing: 8) {
                        Rectangle()
                            .fill(Color.kingGold.opacity(0.3))
                            .frame(width: 40, height: 1)
                        
                        Image(systemName: "diamond.fill")
                            .font(.system(size: 6))
                            .foregroundStyle(.kingGold.opacity(0.5))
                        
                        Rectangle()
                            .fill(Color.kingGold.opacity(0.3))
                            .frame(width: 40, height: 1)
                    }
                    .padding(.top, 6)
                    
                    Text("Explore How Empires Expanded")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                        .tracking(1)
                        .padding(.top, 4)
                }
            }
            .opacity(opacity)
            .scaleEffect(scale)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                opacity = 1
                scale = 1.0
            }
            withAnimation(.easeOut(duration: 1.2).delay(0.2)) {
                crownOffset = 0
            }
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
                shimmerRotation = 360
            }
        }
    }
}

#Preview {
    SplashScreen()
}
