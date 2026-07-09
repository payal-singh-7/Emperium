import SwiftUI

// MARK: - King Detail Screen
struct KingDetailScreen: View {
    let king: King
    @StateObject private var viewModel: KingDetailViewModel
    @State private var showTerritory = false
    @State private var showQuiz = false
    @State private var showComparison = false
    @State private var showBiography = false
    
    init(king: King) {
        self.king = king
        _viewModel = StateObject(wrappedValue: KingDetailViewModel(king: king))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero section
                heroSection
                
                VStack(spacing: 20) {
                    // Highlight chips
                    highlightChipsSection
                    
                    // Read More
                    readMoreButton
                    
                    // Year Selector
                    yearSelectorSection
                    
                    // Territory stat cards
                    if let data = viewModel.currentTerritoryData {
                        statCardsSection(data: data)
                    }
                    
                    // Action buttons
                    actionButtons
                }
                .padding(.horizontal)
                .padding(.top, 20)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle(king.name)
        .navigationBarTitleDisplayMode(.inline)
        .ignoresSafeArea(edges: .top)
        .fullScreenCover(isPresented: $showTerritory) {
            NavigationStack {
                TerritoryExpansionScreen(king: king, initialYearIndex: viewModel.selectedYearIndex)
            }
        }
        .fullScreenCover(isPresented: $showQuiz) {
            NavigationStack {
                QuizScreen(king: king)
            }
        }
        .sheet(isPresented: $showComparison) {
            ComparisonScreen(primaryKing: king)
        }
        .sheet(isPresented: $showBiography) {
            biographySheet
        }
        .onAppear {
            let progress = UserProgress.load()
            progress.markKingExplored(king.id, continent: king.continent)
        }
    }
    
    // MARK: - Hero Section
    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            // Background gradient
            RoyalGradient.hero
                .frame(height: 300)
            
            // Decorative circles
            ZStack {
                Circle()
                    .fill(Color.kingGold.opacity(0.08))
                    .frame(width: 200, height: 200)
                    .offset(x: 120, y: -40)
                
                Circle()
                    .fill(Color.kingGold.opacity(0.04))
                    .frame(width: 300, height: 300)
                    .offset(x: -80, y: 50)
            }
            
            // King icon
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color.kingGold.opacity(0.15))
                            .frame(width: 130, height: 130)
                        
                        Circle()
                            .fill(Color.kingGold.opacity(0.08))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: king.name.kingSymbolName)
                            .font(.system(size: 50))
                            .foregroundStyle(.kingGoldLight.opacity(0.8))
                    }
                    .padding(.trailing, 24)
                    .padding(.bottom, 20)
                }
            }
            
            // Text overlay
            VStack(alignment: .leading, spacing: 6) {
                Text(king.dynasty)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.kingGoldLight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.kingGold.opacity(0.2))
                    .clipShape(Capsule())
                
                Text(king.name)
                    .font(.system(size: 26, weight: .bold, design: .serif))
                    .foregroundStyle(.white)
                    .tracking(0.5)
                
                Text(king.title)
                    .font(.subheadline.weight(.light))
                    .foregroundStyle(.white.opacity(0.75))
                
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                        .foregroundStyle(.kingGoldLight.opacity(0.7))
                    
                    Text("\(king.reignStart) – \(king.reignEnd)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.kingGoldLight)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(king.name), \(king.title), \(king.dynasty), reigned \(king.reignStart) to \(king.reignEnd)")
    }
    
    // MARK: - Highlight Chips
    private var highlightChipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Highlights", systemImage: "sparkles")
                .font(.headline)
                .foregroundStyle(.kingGold)
            
            // Generate chips from key reforms and major battles
            let chips = generateHighlightChips()
            
            FlowLayout(spacing: 8) {
                ForEach(chips, id: \.self) { chip in
                    Text(chip)
                        .highlightChip()
                }
            }
        }
        .padding()
        .cardStyle()
    }
    
    private func generateHighlightChips() -> [String] {
        var chips: [String] = []
        
        // Extract concise labels from reforms and battles
        for data in king.territoryData {
            for reform in data.keyReforms {
                let label = reform
                    .replacingOccurrences(of: "Established ", with: "")
                    .replacingOccurrences(of: "established", with: "")
                    .components(separatedBy: "(").first?
                    .trimmingCharacters(in: .whitespaces) ?? reform
                if label.count <= 30, !chips.contains(label) {
                    chips.append(label)
                }
            }
        }
        
        // Limit to 5 most representative
        return Array(chips.prefix(5))
    }
    
    // MARK: - Read More Button
    private var readMoreButton: some View {
        Button {
            showBiography = true
        } label: {
            HStack {
                Image(systemName: "book.fill")
                    .foregroundStyle(.kingGold)
                Text("Read Biography")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .cardStyle()
        }
    }
    
    // MARK: - Biography Sheet
    private var biographySheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Mini header
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(RoyalGradient.gold)
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: king.name.kingSymbolName)
                                .font(.body)
                                .foregroundStyle(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(king.name)
                                .font(.headline)
                            Text(king.dynasty)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Divider()
                    
                    Text(king.biography)
                        .font(.body)
                        .foregroundStyle(.primary)
                        .lineSpacing(6)
                }
                .padding()
            }
            .navigationTitle("Biography")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showBiography = false
                    }
                }
            }
        }
    }
    
    // MARK: - Year Selector
    private var yearSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Reign Timeline", systemImage: "calendar")
                .font(.headline)
                .foregroundStyle(.kingGold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(viewModel.availableYears.enumerated()), id: \.offset) { index, year in
                        Button {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                viewModel.selectedYearIndex = index
                            }
                            HapticManager.shared.selection()
                            
                            // Track year view for gamification
                            let progress = UserProgress.load()
                            progress.markYearViewed(kingId: king.id, year: year)
                        } label: {
                            Text("\(year)")
                                .font(.subheadline.bold())
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(
                                    viewModel.selectedYearIndex == index
                                    ? AnyShapeStyle(Color.kingGold)
                                    : AnyShapeStyle(Color.kingGold.opacity(0.1))
                                )
                                .foregroundStyle(
                                    viewModel.selectedYearIndex == index ? .white : .kingGold
                                )
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .cardStyle()
    }
    
    // MARK: - Stat Cards
    private func statCardsSection(data: TerritoryYearData) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Territory — \(data.year)", systemImage: "map.fill")
                .font(.headline)
                .foregroundStyle(.kingGold)
            
            // Horizontal stat cards
            HStack(spacing: 12) {
                statCard(icon: "building.columns.fill", value: data.capitalCity, label: "Capital")
                statCard(icon: "arrow.up.left.and.arrow.down.right", value: viewModel.territoryAreaFormatted, label: "Area")
            }
            
            HStack(spacing: 12) {
                statCard(icon: "shield.lefthalf.filled", value: "\(data.majorBattles.count)", label: "Battles")
                statCard(icon: "scroll.fill", value: "\(data.keyReforms.count)", label: "Reforms")
            }
            
            // Major battles as bullet highlights (max 5)
            if !data.majorBattles.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(data.majorBattles.prefix(5), id: \.self) { battle in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundStyle(.kingGold)
                                .padding(.top, 4)
                            
                            Text(battle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .cardStyle()
    }
    
    private func statCard(icon: String, value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.kingGold)
            
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(2)
            
            Text(label)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.kingGold.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                showTerritory = true
            } label: {
                Label("View Territory Expansion", systemImage: "map.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(RoyalGradient.gold)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(RoyalButtonStyle(isPrimary: true))
            
            HStack(spacing: 12) {
                Button {
                    showQuiz = true
                } label: {
                    Label("Imperial Challenge", systemImage: "crown.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(.kingGold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.kingGold.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                
                Button {
                    showComparison = true
                } label: {
                    Label("Compare", systemImage: "arrow.left.arrow.right")
                        .font(.subheadline.bold())
                        .foregroundStyle(.kingGold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.kingGold.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
    }
}

// MARK: - Flow Layout (for chips)
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: ProposedViewSize(width: bounds.width, height: bounds.height), subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }
    
    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }
        
        return (CGSize(width: maxX, height: y + rowHeight), positions)
    }
}
