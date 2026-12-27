import Foundation

/// A short move the closed-notch pet makes now and then, between its normal loops.
enum PetMove: String, CaseIterable {
    case look, smile, hop, wave, steps

    var frameCount: Int {
        switch self {
        case .look: 10
        case .smile: 9
        case .hop: 7
        case .wave, .steps: 8
        }
    }

    var fps: Double {
        switch self {
        case .look, .smile: 5
        case .hop: 10
        case .wave: 7
        case .steps: 6
        }
    }

    /// Whole seconds, because the sprite's clock ticks once a second; the last frame holds.
    var duration: TimeInterval { (Double(frameCount) / fps).rounded(.up) }

    /// One move starts in the first 6 seconds of every 15, so 8 to 19 calm seconds separate two moves.
    private static let slotLength = 15
    private static let startSpread: UInt64 = 6

    /// The move playing at `date`, if any. Seeded, so it needs no stored state.
    static func active(for state: NotchiState, seed: String, at date: Date) -> (move: PetMove, start: Date)? {
        guard state.spriteFamily == .claude, state.emotion == .neutral,
              state.task == .working || state.task == .idle else { return nil }

        let seconds = date.timeIntervalSinceReferenceDate
        let slot = Int((seconds / Double(slotLength)).rounded(.down))
        let offset = Int(SpriteMirrorPolicy.hash("\(seed)|\(slot)|start") % startSpread)
        let start = Double(slot * slotLength + offset)
        let move = move(inSlot: slot, seed: seed)
        guard seconds >= start, seconds < start + move.duration else { return nil }
        return (move, Date(timeIntervalSinceReferenceDate: start))
    }

    /// Even slots pick freely and odd slots avoid both neighbours, so no move plays twice in a row.
    private static func move(inSlot slot: Int, seed: String) -> PetMove {
        var choices = allCases
        if !slot.isMultiple(of: 2) {
            let neighbours = [move(inSlot: slot - 1, seed: seed), move(inSlot: slot + 1, seed: seed)]
            choices.removeAll { neighbours.contains($0) }
        }
        return choices[Int(SpriteMirrorPolicy.hash("\(seed)|\(slot)|move") % UInt64(choices.count))]
    }

    func spriteSheetName(for state: NotchiState, replacing normalSheet: String) -> String {
        let suffix = normalSheet.hasSuffix("_flipped") ? "_flipped" : ""
        return "\(state.spriteFamily.rawValue)_\(state.task.spritePrefix)_\(rawValue)\(suffix)"
    }
}
