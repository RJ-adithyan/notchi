import SwiftUI

/// Hand-placed pixel art drawn with code, so the scene adds no image files and nothing to animate.
enum PixelScenery {
    static let pixel: CGFloat = 2
    /// Thumbnails in Settings are too small for a skyline and keep the plain grass.
    static let minimumSceneHeight: CGFloat = 100
    static let skyFraction: CGFloat = 0.62

    /// Repeatable scatter, so nothing jumps when the view redraws.
    static func scatter(_ index: Int) -> Double {
        let value = sin(Double(index) * 12.9898 + 4.1) * 43758.5453
        return value - floor(value)
    }
}

private extension GraphicsContext {
    func block(_ x: Int, _ y: Int, _ width: Int, _ height: Int, _ color: Color) {
        let pixel = PixelScenery.pixel
        fill(
            Path(CGRect(x: CGFloat(x) * pixel, y: CGFloat(y) * pixel, width: CGFloat(width) * pixel, height: CGFloat(height) * pixel)),
            with: .color(color)
        )
    }

    func cloud(_ x: Int, _ y: Int, opacity: Double) {
        let white = Color.white.opacity(opacity)
        block(x + 4, y, 8, 2, white)
        block(x + 1, y + 2, 15, 2, white)
        block(x, y + 4, 19, 2, white)
    }

    func flower(_ x: Int, _ y: Int, _ petals: Color) {
        block(x, y + 2, 1, 3, Color(red: 0.25, green: 0.49, blue: 0.35))
        block(x - 1, y, 3, 1, petals)
        block(x, y - 1, 1, 3, petals)
        block(x, y, 1, 1, Color(red: 1, green: 0.88, blue: 0.54))
    }
}

/// Sky, sun, clouds and hills behind the grassland.
struct MeadowSkyView: View {
    private static let top = Color(red: 0.37, green: 0.69, blue: 0.90)
    private static let horizon = Color(red: 0.75, green: 0.90, blue: 0.95)
    private static let sun = Color(red: 1, green: 0.89, blue: 0.54)
    private static let farHills = Color(red: 0.56, green: 0.81, blue: 0.69)
    private static let nearHills = Color(red: 0.47, green: 0.74, blue: 0.59)

    var body: some View {
        Canvas { context, size in
            let columns = Int(size.width / PixelScenery.pixel) + 1
            let rows = Int(size.height / PixelScenery.pixel) + 1

            // Kept below the notch and clear of the header buttons.
            let sunX = Int(Double(columns) * 0.68)
            context.block(sunX, rows - 25, 12, 12, Self.sun)
            context.block(sunX - 2, rows - 23, 16, 8, Self.sun)
            context.block(sunX + 2, rows - 27, 8, 16, Self.sun)

            context.cloud(Int(Double(columns) * 0.10), rows - 27, opacity: 0.9)
            context.cloud(Int(Double(columns) * 0.40), rows - 29, opacity: 0.8)
            context.cloud(Int(Double(columns) * 0.84), rows - 25, opacity: 0.85)

            for x in 0..<columns {
                let far = 11 + Int(4 * sin(Double(x) / 17) + 3 * sin(Double(x) / 7 + 1))
                let near = 5 + Int(3 * sin(Double(x) / 23 + 2))
                context.block(x, rows - far, 1, far, Self.farHills)
                context.block(x, rows - near, 1, near, Self.nearHills)
            }
        }
        .background(LinearGradient(colors: [Self.top, Self.horizon], startPoint: .top, endPoint: .bottom))
    }
}

/// Flowers, a pond and the ragged edge where the grass meets the dirt.
struct MeadowDetailsView: View {
    private static let flowerCount = 16
    private static let petals: [Color] = [
        Color(red: 1, green: 0.62, blue: 0.71),
        .white,
        Color(red: 1, green: 0.83, blue: 0.36),
        Color(red: 0.78, green: 0.65, blue: 1),
    ]
    private static let bank = Color(red: 0.31, green: 0.56, blue: 0.42)
    private static let water = Color(red: 0.38, green: 0.71, blue: 0.87)
    private static let glint = Color(red: 0.78, green: 0.94, blue: 1)

    var body: some View {
        Canvas { context, size in
            let columns = Int(size.width / PixelScenery.pixel) + 1
            let rows = Int(size.height / PixelScenery.pixel) + 1

            for index in 0..<Self.flowerCount {
                context.flower(
                    Int(PixelScenery.scatter(index + 3) * Double(columns)),
                    3 + Int(PixelScenery.scatter(index + 90) * Double(max(rows - 14, 1))),
                    Self.petals[index % Self.petals.count]
                )
            }

            let x = Int(Double(columns) * 0.72)
            let y = 5
            context.block(x + 3, y, 28, 13, Self.bank)
            context.block(x, y + 1, 34, 11, Self.bank)
            context.block(x + 3, y + 1, 28, 11, Self.water)
            context.block(x + 1, y + 3, 32, 7, Self.water)
            context.block(x + 7, y + 3, 8, 1, Self.glint)
            context.block(x + 18, y + 7, 7, 1, Self.glint)

            for x in stride(from: 0, to: columns, by: 3) {
                let height = 1 + Int(PixelScenery.scatter(x) * 3)
                context.block(x, rows - 1 - height, 3, height + 1, DirtBackgroundView.soil)
            }
        }
    }
}

/// The dirt under the island, behind the session list.
struct DirtBackgroundView: View {
    static let soil = Color(red: 0.29, green: 0.19, blue: 0.16)
    private static let lightStone = Color(red: 0.42, green: 0.29, blue: 0.24)
    private static let darkStone = Color(red: 0.23, green: 0.15, blue: 0.13)
    private static let stoneCount = 90

    var body: some View {
        Canvas { context, size in
            let columns = Double(size.width / PixelScenery.pixel)
            let rows = Double(size.height / PixelScenery.pixel)
            for index in 0..<Self.stoneCount {
                context.block(
                    Int(PixelScenery.scatter(index) * columns),
                    Int(PixelScenery.scatter(index + 200) * rows),
                    2 + Int(PixelScenery.scatter(index + 7) * 3),
                    2,
                    index.isMultiple(of: 3) ? Self.lightStone : Self.darkStone
                )
            }
        }
        .background(Self.soil)
        .accessibilityHidden(true)
    }
}

/// A bar made of blocks. Any use above zero lights at least one block.
struct PixelBar: View {
    let fraction: Double
    let blockWidth: CGFloat
    let color: Color
    var gap: CGFloat = 1.5

    static func litBlocks(fraction: Double, total: Int) -> Int {
        guard fraction > 0 else { return 0 }
        return min(total, max(1, Int((fraction * Double(total)).rounded())))
    }

    var body: some View {
        Canvas { context, size in
            let total = max(1, Int((size.width + gap) / (blockWidth + gap)))
            let width = (size.width + gap) / CGFloat(total) - gap
            let lit = Self.litBlocks(fraction: fraction, total: total)
            for index in 0..<total {
                let block = CGRect(x: CGFloat(index) * (width + gap), y: 0, width: width, height: size.height)
                context.fill(Path(block), with: .color(index < lit ? color : TerminalColors.woodEdge))
            }
        }
    }
}
