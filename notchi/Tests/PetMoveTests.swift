import AppKit
import XCTest
@testable import notchi

@MainActor
final class PetMoveTests: XCTestCase {
    func testMovesAreSpacedVariedAndNeverRepeatBackToBack() {
        let state = NotchiState(task: .working)
        var plays: [(move: PetMove, start: Date)] = []
        for second in 800_000_000..<800_007_200 {
            let date = Date(timeIntervalSinceReferenceDate: Double(second))
            guard let play = PetMove.active(for: state, seed: "session", at: date),
                  play.start != plays.last?.start else { continue }
            plays.append(play)
        }

        XCTAssertEqual(Set(plays.map(\.move)), Set(PetMove.allCases))
        for (previous, next) in zip(plays, plays.dropFirst()) {
            XCTAssertNotEqual(previous.move, next.move)
            let calm = next.start.timeIntervalSince(previous.start) - previous.move.duration
            XCTAssertTrue((8...19).contains(calm), "calm gap was \(calm)")
        }
    }

    func testOnlyTheNeutralClaudePetMovesWhileWorkingOrIdle() {
        let still = [
            NotchiState(task: .waiting),
            NotchiState(task: .sleeping),
            NotchiState(task: .working, emotion: .sad),
            NotchiState(task: .working, spriteFamily: .codex),
        ]
        for state in still {
            for second in 0..<60 {
                XCTAssertNil(PetMove.active(for: state, seed: "session", at: Date(timeIntervalSinceReferenceDate: Double(second))))
            }
        }
    }

    func testEveryMoveHasASheetWithItsFrameCount() throws {
        for move in PetMove.allCases {
            for (task, normal) in [(NotchiTask.idle, "claude_idle_neutral"), (.working, "claude_working_neutral"), (.working, "claude_working_neutral_flipped")] {
                let name = move.spriteSheetName(for: NotchiState(task: task), replacing: normal)
                let size = try XCTUnwrap(NSImage(named: name), name).size
                XCTAssertEqual(size.width / size.height, CGFloat(move.frameCount), name)
            }
        }
    }
}
