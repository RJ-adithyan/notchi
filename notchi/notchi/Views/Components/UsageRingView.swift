import SwiftUI

struct UsageRingView: View {
    let content: NotchContentView.CollapsedRingContent
    var isStale: Bool = false

    private static let standardDiameter: CGFloat = 15
    private static let standardLineWidth: CGFloat = 3
    private static let criticalDiameter: CGFloat = 20
    private static let criticalLineWidth: CGFloat = 2
    private static let criticalPercentage = 90
    private static let fullPercentage = 100
    private static let valueLabelFontSize: CGFloat = 10

    private static let backdrop = Color(red: 0.11, green: 0.23, blue: 0.32).opacity(0.9)

    @State private var drawProgress: CGFloat = 0

    private var clampedPercentage: Int {
        switch content {
        case .percentage(let percentage): min(max(percentage, 0), 100)
        case .unlimited: 0
        }
    }

    private var isUnlimited: Bool {
        content == .unlimited
    }

    /// The number inside the ring once it is too full to tell apart by its arc; three digits don't fit.
    var valueLabel: String? {
        guard case .percentage = content, clampedPercentage >= Self.criticalPercentage else { return nil }
        return clampedPercentage >= Self.fullPercentage ? "!" : String(clampedPercentage)
    }

    var diameter: CGFloat {
        valueLabel == nil ? Self.standardDiameter : Self.criticalDiameter
    }

    var lineWidth: CGFloat {
        valueLabel == nil ? Self.standardLineWidth : Self.criticalLineWidth
    }

    /// The stroke used to run half outside the diameter, so the blocks cover the same area.
    private var ringSize: CGFloat { diameter + lineWidth }

    private var ringColor: Color {
        let usage = TerminalColors.usageColor(forPercentUsed: clampedPercentage)
        // Green gets lost against the hills behind the ring.
        let base = usage == TerminalColors.green ? Color.white : usage
        return isStale ? base.opacity(0.5) : base
    }

    var body: some View {
        ZStack {
            if isUnlimited {
                Image(systemName: "infinity")
                    .font(.system(size: diameter * 0.85, weight: .bold))
                    .foregroundStyle(ringColor)
                    .opacity(Double(drawProgress))
                    .accessibilityLabel(String(localized: "No spending cap"))
            } else {
                PixelRing(fraction: Double(drawProgress))
                    .fill(Color.white.opacity(0.22))
                    .frame(width: ringSize, height: ringSize)
                PixelRing(fraction: Double(clampedPercentage) / 100 * Double(drawProgress))
                    .fill(ringColor)
                    .frame(width: ringSize, height: ringSize)
                if let valueLabel {
                    Text(valueLabel)
                        .font(.system(size: Self.valueLabelFontSize, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(ringColor)
                        .opacity(Double(drawProgress))
                        .contentTransition(.numericText())
                }
            }
        }
        .frame(width: isUnlimited ? nil : diameter, height: diameter)
        .background {
            if !isUnlimited {
                Circle()
                    .fill(Self.backdrop.opacity(Double(drawProgress)))
                    .frame(width: ringSize + 4, height: ringSize + 4)
            }
        }
        .fixedSize()
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.65)) { drawProgress = 1 }
        }
        .animation(.easeInOut(duration: 0.3), value: clampedPercentage)
    }
}

#Preview {
    HStack(spacing: 12) {
        UsageRingView(content: .percentage(25))
        UsageRingView(content: .percentage(65))
        UsageRingView(content: .percentage(95))
        UsageRingView(content: .percentage(100))
        UsageRingView(content: .unlimited)
        UsageRingView(content: .unlimited, isStale: true)
    }
    .padding()
    .background(Color.black)
}
