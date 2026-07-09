import SwiftUI

// MARK: - Year Slider
struct YearSlider: View {
    let years: [Int]
    @Binding var sliderValue: Double
    var onChanged: ((Double) -> Void)? = nil
    
    var body: some View {
        VStack(spacing: 8) {
            // Year label
            if !years.isEmpty {
                let index = Int(sliderValue.rounded())
                let safeIndex = min(max(index, 0), years.count - 1)
                
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.caption)
                        .foregroundStyle(.kingGold.opacity(0.7))
                    
                    Text("Year \(years[safeIndex])")
                        .font(.title2.bold())
                        .foregroundStyle(.kingGold)
                        .contentTransition(.numericText())
                        .animation(.easeInOut, value: sliderValue)
                }
            }
            
            // Slider
            Slider(
                value: $sliderValue,
                in: 0...Double(max(0, years.count - 1)),
                step: 1
            ) {
                Text("Year")
            } minimumValueLabel: {
                if let first = years.first {
                    Text("\(first)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.kingGold.opacity(0.6))
                }
            } maximumValueLabel: {
                if let last = years.last {
                    Text("\(last)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.kingGold.opacity(0.6))
                }
            }
            .tint(.kingGold)
            .onChange(of: sliderValue) { _, newValue in
                onChanged?(newValue)
            }
            
            // Year markers
            HStack {
                ForEach(Array(years.enumerated()), id: \.offset) { index, year in
                    if index > 0 { Spacer() }
                    
                    VStack(spacing: 2) {
                        Circle()
                            .fill(Int(sliderValue.rounded()) == index ? Color.kingGold : Color.kingGold.opacity(0.2))
                            .frame(width: 8, height: 8)
                        
                        Text("\(year)")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(Int(sliderValue.rounded()) == index ? .kingGold : .secondary)
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding()
        .cardStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Year timeline slider")
    }
}
