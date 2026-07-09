import SwiftUI

// MARK: - Territory Expansion Screen
struct TerritoryExpansionScreen: View {
    let king: King
    @StateObject private var viewModel: TerritoryViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(king: King, initialYearIndex: Int = 0) {
        self.king = king
        _viewModel = StateObject(wrappedValue: TerritoryViewModel(king: king, initialYearIndex: initialYearIndex))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Year Slider
                YearSlider(
                    years: viewModel.availableYears,
                    sliderValue: $viewModel.sliderValue,
                    onChanged: { value in
                        viewModel.updateYear(from: value)
                    }
                )
                .padding(.horizontal)
                
                // Offline Map
                MapOverlayView(
                    polygons: viewModel.currentPolygons,
                    region: viewModel.mapRegion
                )
                .frame(height: 380)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.kingGold.opacity(0.2), lineWidth: 0.5)
                )
                .shadow(color: .kingGold.opacity(0.08), radius: 12, y: 6)
                .padding(.horizontal)
                .accessibilityLabel("Map showing \(king.name)'s territory in year \(viewModel.selectedYear)")
                
                // Area info
                HStack {
                    Label("Estimated Area", systemImage: "arrow.up.left.and.arrow.down.right")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Spacer()
                    
                    Text(viewModel.areaFormatted)
                        .font(.headline)
                        .foregroundStyle(.kingGold)
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .cardStyle()
                .padding(.horizontal)
                
                // Legend
                TerritoryLegend(territories: viewModel.currentPolygons)
                    .padding(.horizontal)
                
                // Structured data below map
                if let data = viewModel.currentTerritoryData {
                    structuredDataSections(data: data)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Territory Expansion")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Close") {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Text(king.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Structured Data Sections
    @ViewBuilder
    private func structuredDataSections(data: TerritoryYearData) -> some View {
        VStack(spacing: 16) {
            // Capital City
            sectionCard(title: "Capital City", icon: "building.columns.fill") {
                Text(data.capitalCity)
                    .font(.body)
                    .foregroundStyle(.primary)
            }
            
            // Major Battles (max 5)
            if !data.majorBattles.isEmpty {
                sectionCard(title: "Major Battles", icon: "shield.lefthalf.filled") {
                    ForEach(data.majorBattles.prefix(5), id: \.self) { battle in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(.imperialRed)
                                .padding(.top, 5)
                            
                            Text(battle)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                        }
                    }
                }
            }
            
            // Key Reforms (max 5)
            if !data.keyReforms.isEmpty {
                sectionCard(title: "Key Reforms", icon: "scroll.fill") {
                    ForEach(data.keyReforms.prefix(5), id: \.self) { reform in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(.green)
                            
                            Text(reform)
                                .font(.subheadline)
                                .foregroundStyle(.primary)
                        }
                    }
                }
            }
            
            // Timeline Events
            if !data.timelineEvents.isEmpty {
                sectionCard(title: "Timeline", icon: "clock.arrow.circlepath") {
                    ForEach(data.timelineEvents) { event in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(event.year)")
                                .font(.caption.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.kingGold)
                                .clipShape(Capsule())
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.title)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.primary)
                                
                                Text(event.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .padding(.horizontal)
    }
    
    private func sectionCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.kingGold)
            
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}
