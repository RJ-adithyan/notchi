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

/// The meadow in miniature on both sides of the closed notch. It breaks up into black before it reaches the camera.
struct NotchMeadowView: View {
    /// The black middle that the camera takes up.
    let cameraWidth: CGFloat

    @Environment(\.displayScale) private var displayScale

    private static let fadeColumns = 8
    private static let soilRows = 2
    private static let grassRows = 3
    private static let hillRows = 8
    private static let hill = Color(red: 0.56, green: 0.81, blue: 0.69)
    private static let grass = Color(red: 0.38, green: 0.69, blue: 0.53)
    private static let grassTip = Color(red: 0.53, green: 0.83, blue: 0.65)
    private static let flowerStem = Color(red: 0.25, green: 0.49, blue: 0.35)
    private static let flowerHeart = Color(red: 1, green: 0.88, blue: 0.54)
    private static let petals = [Color(red: 1, green: 0.62, blue: 0.71), Color(red: 0.78, green: 0.65, blue: 1)]

    /// Whole screen pixels at either scale, so the blocks stay sharp.
    private var pixel: CGFloat { displayScale >= 2 ? 1.5 : 2 }

    /// How much of a column is drawn: all of it at the outer edge, thinning out toward the camera.
    static func coverage(column: Int, columns: Int) -> Double {
        min(1, max(0, Double(columns - column) / Double(fadeColumns + 1)))
    }

    var body: some View {
        Canvas { context, size in
            let columns = Int(((size.width - cameraWidth) / 2 / pixel).rounded(.up))
            let rows = Int((size.height / pixel).rounded(.up))
            guard columns > 0 else { return }

            for side in 0..<2 {
                // Columns count inward from the outer edge, rows up from the bottom.
                func block(_ column: Int, _ row: Int, _ color: Color) {
                    let x = side == 0 ? CGFloat(column) * pixel : size.width - CGFloat(column + 1) * pixel
                    let y = size.height - CGFloat(row + 1) * pixel
                    context.fill(Path(CGRect(x: x, y: y, width: pixel, height: pixel)), with: .color(color))
                }

                for column in 0..<columns {
                    let coverage = Self.coverage(column: column, columns: columns)
                    let grassTop = Self.soilRows + Self.grassRows + (PixelScenery.scatter(column / 2 + side * 40) > 0.6 ? 1 : 0)
                    let hillTop = Self.hillRows + Int(2.5 * sin(Double(column) / 6 + Double(side) * 2))
                    for row in 0..<rows where PixelScenery.scatter(column * 31 + row * 7 + side * 997) < coverage {
                        let color: Color = if row < Self.soilRows {
                            DirtBackgroundView.soil
                        } else if row < grassTop - 1 {
                            Self.grass
                        } else if row < grassTop {
                            Self.grassTip
                        } else if row < hillTop {
                            Self.hill
                        } else {
                            Self.sky(height: Double(row) / Double(rows))
                        }
                        block(column, row, color)
                    }
                }

                let flower = 8 // Clear of the curved top corners.
                let flowerRow = Self.soilRows + Self.grassRows + 3
                for row in (flowerRow - 3)..<flowerRow { block(flower, row, Self.flowerStem) }
                for (x, y) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                    block(flower + x, flowerRow + y, Self.petals[side])
                }
                block(flower, flowerRow, Self.flowerHeart)

                for x in 0..<8 { block(7 + x, rows - 7, .white.opacity(0.85)) }
                for x in 2..<6 { block(7 + x, rows - 6, .white.opacity(0.85)) }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static func sky(height: Double) -> Color {
        Color(red: 0.75 - 0.38 * height, green: 0.90 - 0.21 * height, blue: 0.95 - 0.05 * height)
    }
}

/// A ring made of square blocks, filled clockwise from the top.
struct PixelRing: Shape {
    var fraction: Double
    var block: CGFloat = 2

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    /// Block positions on a grid of `count` by `count`, in clockwise order from the top.
    static func cells(count: Int, thickness: Double) -> [(x: Int, y: Int)] {
        let middle = Double(count - 1) / 2
        let outer = Double(count) / 2 + 0.1
        var cells: [(angle: Double, x: Int, y: Int)] = []
        for y in 0..<count {
            for x in 0..<count {
                let dx = Double(x) - middle, dy = Double(y) - middle
                let distance = (dx * dx + dy * dy).squareRoot()
                guard distance < outer, distance > outer - thickness else { continue }
                let angle = atan2(dx, -dy)
                cells.append((angle < 0 ? angle + 2 * .pi : angle, x, y))
            }
        }
        return cells.sorted { $0.angle < $1.angle }.map { ($0.x, $0.y) }
    }

    func path(in rect: CGRect) -> Path {
        let count = max(1, Int((rect.width / block).rounded()))
        // A thinner ring leaves room for the number once the ring is large.
        let cells = Self.cells(count: count, thickness: count > 9 ? 1.2 : 1.7)
        let lit = PixelBar.litBlocks(fraction: fraction, total: cells.count)
        var path = Path()
        for cell in cells.prefix(lit) {
            path.addRect(CGRect(
                x: rect.minX + CGFloat(cell.x) * block,
                y: rect.minY + CGFloat(cell.y) * block,
                width: block,
                height: block
            ))
        }
        return path
    }
}
