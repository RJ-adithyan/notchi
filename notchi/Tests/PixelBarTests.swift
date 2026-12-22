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

@MainActor
final class NotchSceneryTests: XCTestCase {
    func testMeadowIsSolidAtTheEdgeAndThinsTowardTheCamera() {
        XCTAssertEqual(NotchMeadowView.coverage(column: 0, columns: 24), 1)
        XCTAssertLessThan(NotchMeadowView.coverage(column: 23, columns: 24), 0.2)
        XCTAssertEqual(NotchMeadowView.coverage(column: 24, columns: 24), 0)
    }

    func testPixelRingStartsAtTheTopAndGoesClockwise() throws {
        let cells = PixelRing.cells(count: 9, thickness: 1.7)
        let first = try XCTUnwrap(cells.first)
        XCTAssertEqual(first.x, 4)
        XCTAssertLessThan(first.y, 2)
        XCTAssertGreaterThan(cells[cells.count / 4].x, 6)
    }
}
