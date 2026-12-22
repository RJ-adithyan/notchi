import SwiftUI

struct SessionRowView: View {
    let session: SessionData
    let title: String
    let isSelected: Bool
    let isHovered: Bool
    /// A T3 Code delegate, listed under the chat that started it.
    var isDelegate = false
    let onTap: () -> Void
    let onHover: (Bool) -> Void
    let onDelete: () -> Void

    @Environment(\.panelScale) private var panelScale
    @State private var isTrashHovered = false

    private static let delegateIndent: CGFloat = 12
    private static let portraitSize: CGFloat = 36
    private static let portraitSky = Color(red: 0.53, green: 0.77, blue: 0.91)
    private static let portraitGrass = Color(red: 0.44, green: 0.71, blue: 0.51)

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 10) {
                if isDelegate {
                    Text(verbatim: "└")
                        .panelFont(size: 11)
                        .foregroundColor(TerminalColors.dimmedText)
                        .accessibilityHidden(true)
                }

                portrait

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(title)
                            .panelFont(size: 12, weight: .medium)
                            .foregroundColor(TerminalColors.woodText)
                            .lineLimit(1)
                            .layoutPriority(1)

                        if let account = badgeAccount {
                            ClaudeAccountBadge(account: account)
                        }
                    }

                    if let preview = session.activityPreview {
                        Text(preview)
                            .panelFont(size: 10)
                            .foregroundColor(TerminalColors.woodSecondaryText)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 5) {
                    // The trash takes the tag's place on hover, so the row keeps its width.
                    SessionStatusTag(task: session.task)
                        .opacity(isHovered ? 0 : 1)
                        .overlay(alignment: .trailing) {
                            if isHovered { trashButton }
                        }

                    if let contextTokens = session.contextTokens {
                        ContextUsageBar(usage: ContextUsage(usedTokens: contextTokens, windowTokens: session.contextWindowTokens))
                    }
                }
                .fixedSize()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, isDelegate ? Self.delegateIndent : 0)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
            .background(WoodSignBackground(isLit: isSelected || isHovered))
        }
        .buttonStyle(.plain)
        .onHover(perform: onHover)
        // The button only appears on hover, so keyboard and VoiceOver users reach remove from here.
        .accessibilityAction(named: Text("Remove session"), onDelete)
    }

    private var portrait: some View {
        let state = session.state
        let size = Self.portraitSize * panelScale
        return SpriteSheetView(
            spriteSheet: state.spriteSheetName,
            frameCount: state.frameCount,
            columns: state.columns,
            fps: state.animationFPS
        )
        .frame(width: size, height: size)
        .background(alignment: .bottom) {
            Self.portraitGrass.frame(height: size * 0.25)
        }
        .background(Self.portraitSky)
        .clipShape(RoundedRectangle(cornerRadius: 3))
        .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(TerminalColors.woodEdge, lineWidth: 2))
        .accessibilityHidden(true)
    }

    private var trashButton: some View {
        Button(action: onDelete) {
            Image(systemName: "trash")
                .panelFont(size: 11)
                .foregroundColor(isTrashHovered ? TerminalColors.woodText : TerminalColors.woodSecondaryText)
                .frame(width: 20, height: 20)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(String(localized: "Remove session"))
        .onHover { isTrashHovered = $0 }
        .onDisappear { isTrashHovered = false }
    }

    private var badgeAccount: ClaudeAccount? {
        let accounts = ClaudeAccountStore.shared
        guard session.provider == .claude, accounts.showsAccountBadges else { return nil }
        return accounts.account(forSessionDirectory: session.claudeConfigDirectory)
    }
}

/// What the session is doing, in words.
private struct SessionStatusTag: View {
    let task: NotchiTask

    private var label: String {
        switch task {
        case .working: String(localized: "Working")
        case .compacting: String(localized: "Compacting")
        case .waiting: String(localized: "Needs you")
        case .sleeping: String(localized: "Asleep")
        case .idle, .waving: String(localized: "Ready")
        }
    }

    private var color: Color {
        switch task {
        case .working, .compacting: Color(red: 0.55, green: 0.88, blue: 0.62)
        case .waiting: Color(red: 1, green: 0.79, blue: 0.36)
        case .sleeping: Color(red: 0.70, green: 0.77, blue: 0.91)
        case .idle, .waving: TerminalColors.woodSecondaryText
        }
    }

    var body: some View {
        Text(label)
            .panelFont(size: 9, weight: .bold)
            .foregroundColor(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(TerminalColors.woodEdge.opacity(0.55), in: RoundedRectangle(cornerRadius: 2))
    }
}

private struct WoodSignBackground: View {
    let isLit: Bool

    var body: some View {
        (isLit ? TerminalColors.woodHover : TerminalColors.wood)
            .overlay(alignment: .top) {
                TerminalColors.woodShine.frame(height: 4)
            }
            .overlay(Rectangle().strokeBorder(TerminalColors.woodEdge, lineWidth: 2))
    }
}

private struct ClaudeAccountBadge: View {
    let account: ClaudeAccount

    @Environment(\.panelScale) private var panelScale

    private static let horizontalPadding: CGFloat = 5
    private static let verticalPadding: CGFloat = 1
    private static let backgroundOpacity = 0.18

    var body: some View {
        Text(account.name)
            .panelFont(size: 9, weight: .semibold)
            .foregroundColor(account.color.color)
            .lineLimit(1)
            .padding(.horizontal, Self.horizontalPadding * panelScale)
            .padding(.vertical, Self.verticalPadding * panelScale)
            .background(account.color.color.opacity(Self.backgroundOpacity), in: Capsule())
            .fixedSize()
    }
}
