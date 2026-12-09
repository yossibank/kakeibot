import DesignSystem
import SwiftUI

struct SettingsEditHeader: View {
    @Binding var isMenuOpen: Bool

    @Environment(\.isSettingsEditPushed) private var isPushed

    let title: String
    let isEditing: Bool
    let isHidden: Bool

    var canHide = true
    var canDelete = true
    var subtitle: String?

    let onClose: () -> Void
    let onHide: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack {
            RingButton(systemImage: closeImage, action: onClose)
                .frame(width: Self.sideWidth, alignment: .leading)

            Spacer()

            VStack(spacing: Spacing.xs) {
                SheetTitle(title, wraps: false)

                if let subtitle {
                    Text(subtitle)
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                }
            }

            Spacer()

            ZStack {
                if isEditing {
                    RingButton(systemImage: "ellipsis", style: menuStyle) {
                        openMenu(true)
                    }
                }
            }
            .frame(width: Self.sideWidth, alignment: .trailing)
        }
        .overlay {
            if isMenuOpen {
                scrim
            }
        }
        .overlay(alignment: .topTrailing) {
            if isMenuOpen {
                menu
            }
        }
        .zIndex(1)
        .haptic(.impact(weight: .medium), trigger: isMenuOpen) { _, isOpen in
            isOpen
        }
    }
}

private extension SettingsEditHeader {
    var scrim: some View {
        Scrim(.menu)
            .frame(width: Self.scrimSize, height: Self.scrimSize)
            .ignoresSafeArea()
            .onTapGesture {
                openMenu(false)
            }
            .transition(.opacity)
    }

    var menu: some View {
        MenuPanel(width: Self.menuWidth) {
            if canHide {
                MenuRow(hideTitle, systemImage: hideImage) {
                    openMenu(false)
                    onHide()
                }
            }

            if canHide,
               canDelete {
                MenuDivider()
            }

            if canDelete {
                MenuRow("削除", systemImage: "trash", isDestructive: true) {
                    openMenu(false)
                    onDelete()
                }
            }
        }
        .offset(y: Self.menuTop)
        .transition(.scale(scale: 0.95, anchor: .topTrailing).combined(with: .opacity))
    }
}

private extension SettingsEditHeader {
    static let sideWidth: CGFloat = 44
    static let menuWidth: CGFloat = 236
    static let menuTop: CGFloat = 48
    static let scrimSize: CGFloat = 4000

    var closeImage: String {
        isPushed ? "chevron.left" : "xmark"
    }

    var menuStyle: RingButton.Style {
        isHidden ? .prominent : .plain
    }

    var hideTitle: String {
        isHidden ? "表示に戻す" : "非表示にする"
    }

    var hideImage: String {
        isHidden ? "eye" : "eye.slash"
    }

    func openMenu(_ isOpen: Bool) {
        guard isMenuOpen != isOpen else {
            return
        }

        withAnimation(.snappy(duration: 0.25)) {
            isMenuOpen = isOpen
        }
    }
}

extension EnvironmentValues {
    @Entry var isSettingsEditPushed = false
}
