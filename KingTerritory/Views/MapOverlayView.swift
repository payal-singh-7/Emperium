import SwiftUI

// MARK: - Offline Map View (Canvas-based, no internet required)
struct MapOverlayView: View {
    let polygons: [RegionPolygon]
    let region: MapRegionData
    
    @State private var animatedPolygons: [RegionPolygon] = []
    
    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.06, green: 0.08, blue: 0.14),
                                Color(red: 0.08, green: 0.10, blue: 0.18)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                // Grid lines for map feel
                Canvas { context, canvasSize in
                    drawGridLines(context: context, size: canvasSize)
                }
                .opacity(0.15)
                
                // World outline
                Canvas { context, canvasSize in
                    drawWorldOutline(context: context, size: canvasSize)
                }
                .opacity(0.2)
                
                // Territory polygons
                Canvas { context, canvasSize in
                    for polygon in animatedPolygons {
                        drawPolygon(polygon, context: context, size: canvasSize)
                    }
                }
                
                // Region labels
                ForEach(animatedPolygons) { polygon in
                    let center = polygonCenter(polygon, in: size)
                    Text(polygon.name)
                        .font(.system(size: max(8, min(11, size.width / 35)), weight: .medium))
                        .foregroundStyle(.white.opacity(0.85))
                        .shadow(color: .black.opacity(0.8), radius: 3, x: 0, y: 1)
                        .position(center)
                        .allowsHitTesting(false)
                }
                
                // Compass rose
                VStack {
                    HStack {
                        Spacer()
                        compassRose
                            .padding(12)
                    }
                    Spacer()
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6)) {
                animatedPolygons = polygons
            }
        }
        .onChange(of: polygons.map(\.id)) { _, _ in
            withAnimation(.easeInOut(duration: 0.8)) {
                animatedPolygons = polygons
            }
        }
    }
    
    // MARK: - Compass Rose
    private var compassRose: some View {
        ZStack {
            Circle()
                .fill(Color.black.opacity(0.4))
                .frame(width: 32, height: 32)
            
            Circle()
                .stroke(Color.kingGold.opacity(0.5), lineWidth: 0.5)
                .frame(width: 32, height: 32)
            
            VStack(spacing: 0) {
                Image(systemName: "arrowtriangle.up.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(.kingGold)
                
                Text("N")
                    .font(.system(size: 7, weight: .bold))
                    .foregroundStyle(.kingGold)
            }
        }
    }
    
    // MARK: - Grid Lines
    private func drawGridLines(context: GraphicsContext, size: CGSize) {
        let horizontalLines = 8
        let verticalLines = 10
        
        for i in 0...horizontalLines {
            let y = CGFloat(i) / CGFloat(horizontalLines) * size.height
            var path = Path()
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))
            context.stroke(path, with: .color(.kingGold.opacity(0.3)), lineWidth: 0.3)
        }
        
        for i in 0...verticalLines {
            let x = CGFloat(i) / CGFloat(verticalLines) * size.width
            var path = Path()
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: size.height))
            context.stroke(path, with: .color(.kingGold.opacity(0.3)), lineWidth: 0.3)
        }
    }
    
    // MARK: - World Outline (simplified continental shapes)
    private func drawWorldOutline(context: GraphicsContext, size: CGSize) {
        // Simplified continental outlines for visual reference
        let continents: [[(Double, Double)]] = [
            // Europe rough outline
            [(48, 355), (52, 0), (55, 10), (60, 15), (65, 25), (60, 35), (55, 30), (50, 25), (45, 15), (42, 5), (43, 358)],
            // Africa rough outline
            [(35, 350), (30, 0), (25, 10), (15, 15), (5, 10), (0, 15), (-5, 20), (-15, 25), (-25, 27), (-33, 18), (-30, 28), (-20, 35), (-10, 40), (5, 42), (15, 40), (25, 35), (30, 32), (35, 10)],
            // Asia rough outline
            [(42, 30), (45, 40), (50, 50), (55, 60), (60, 70), (65, 80), (70, 100), (65, 110), (55, 120), (45, 130), (40, 130), (35, 120), (30, 110), (25, 105), (20, 100), (15, 105), (10, 100), (8, 95), (15, 80), (22, 75), (25, 68), (30, 70), (35, 65), (32, 55), (35, 45), (38, 35)]
        ]
        
        for continent in continents {
            let points = continent.map { (lat, lon) -> CGPoint in
                latLonToPoint(lat: lat, lon: lon, size: size)
            }
            
            guard points.count > 2 else { continue }
            
            var path = Path()
            path.move(to: points[0])
            for point in points.dropFirst() {
                path.addLine(to: point)
            }
            path.closeSubpath()
            
            context.stroke(path, with: .color(.kingGold.opacity(0.5)), lineWidth: 0.8)
            context.fill(path, with: .color(.kingGold.opacity(0.03)))
        }
    }
    
    // MARK: - Polygon Drawing
    private func drawPolygon(_ polygon: RegionPolygon, context: GraphicsContext, size: CGSize) {
        let points = polygon.coordinates.map { coord -> CGPoint in
            latLonToPoint(lat: coord[0], lon: coord[1], size: size)
        }
        
        guard points.count > 2 else { return }
        
        var path = Path()
        path.move(to: points[0])
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        path.closeSubpath()
        
        let color = Color(hex: polygon.colorHex)
        
        // Fill with semi-transparent golden color
        context.fill(path, with: .color(color.opacity(0.4)))
        
        // Stroke with brighter golden border
        context.stroke(path, with: .color(.kingGold.opacity(0.9)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
        
        // Inner glow stroke
        context.stroke(path, with: .color(color.opacity(0.6)), style: StrokeStyle(lineWidth: 0.5))
    }
    
    // MARK: - Coordinate Conversion
    private func latLonToPoint(lat: Double, lon: Double, size: CGSize) -> CGPoint {
        let centerLat = region.centerLat
        let centerLon = region.centerLon
        let spanLat = region.spanLat
        let spanLon = region.spanLon
        
        let x = (lon - (centerLon - spanLon / 2)) / spanLon * Double(size.width)
        let y = ((centerLat + spanLat / 2) - lat) / spanLat * Double(size.height)
        
        return CGPoint(x: x, y: y)
    }
    
    private func polygonCenter(_ polygon: RegionPolygon, in size: CGSize) -> CGPoint {
        let points = polygon.coordinates.map { coord -> CGPoint in
            latLonToPoint(lat: coord[0], lon: coord[1], size: size)
        }
        guard !points.isEmpty else { return .zero }
        let sumX = points.reduce(0.0) { $0 + $1.x }
        let sumY = points.reduce(0.0) { $0 + $1.y }
        return CGPoint(x: sumX / CGFloat(points.count), y: sumY / CGFloat(points.count))
    }
}

// MARK: - Map Region Data (replaces MKCoordinateRegion)
struct MapRegionData: Equatable {
    let centerLat: Double
    let centerLon: Double
    let spanLat: Double
    let spanLon: Double
}
