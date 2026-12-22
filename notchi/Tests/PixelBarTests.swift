import XCTest
@testable import notchi

@MainActor
final class PixelBarTests: XCTestCase {
    func testLitBlocksCoverEmptySmallAndFullUse() {
        XCTAssertEqual(PixelBar.litBlocks(fraction: 0, total: 40), 0)
        XCTAssertEqual(PixelBar.litBlocks(fraction: 0.001, total: 40), 1)
        XCTAssertEqual(PixelBar.litBlocks(fraction: 0.5, total: 40), 20)
        XCTAssertEqual(PixelBar.litBlocks(fraction: 1.4, total: 40), 40)
    }
}
