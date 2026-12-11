import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct HomeCustomizeCard: View {
    @Binding var glowing: SetupItem?

    @State private var layout = Layout()

    @Environment(\.themeStyle) private var themeStyle

    let model: SetupModel
    let appIcon: AppIconListModel
    let isSheetOpen: Bool
    let onOpen: (SetupItem) -> Void
    let onChange: (SetupItem) -> Void
    let onSheetClose: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            CardHeader("自分好みにカスタマイズ", onClose: onClose)

            ScrollView(.horizontal) {
                HStack(spacing: Spacing.m) {
                    ForEach(SetupItem.customize) { item in
                        Button {
                            onOpen(item)
                        } label: {
                            tile(item)
                        }
                        .buttonStyle(.plain)
                        .onChange(of: value(for: item)) {
                            if isSheetOpen {
                                onChange(item)
                            }
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, 16, for: .scrollContent)
            .contentMargins(.vertical, 8, for: .scrollContent)
            .scrollClipDisabled()
            .mask {
                Rectangle()
                    .padding(.vertical, -Self.shadowRoom)
            }
            .padding(.horizontal, -16)
            .padding(.vertical, -8)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.l)
        .card()
        .onChange(of: isSheetOpen) { _, isOpen in
            if !isOpen {
                onSheetClose()
            }
        }
        .onChange(of: glowing) { _, item in
            take(item)
        }
        .task(id: layout.glow) {
            guard !layout.glow.isEmpty else {
                return
            }

            try? await Task.sleep(for: Self.glowDuration)

            withAnimation(.easeOut(duration: 0.6)) {
                layout.glow = [:]
            }
        }
    }
}

private extension HomeCustomizeCard {
    struct Layout {
        var glow: [SetupItem: Double] = [:]
    }
}

private extension HomeCustomizeCard {
    func tile(_ item: SetupItem) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Image(systemName: item.systemImage)
                .sansFont(.callout, weight: .light)
                .foregroundStyle(Palette.accent)

            Spacer(minLength: 8)

            Text(item.title)
                .textFont(.caption)
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(Self.textScale)

            Text(value(for: item))
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(Self.textScale)
                .contentTransition(.opacity)
        }
        .padding(Spacing.m)
        .frame(width: Self.tileSize.width, height: Self.tileSize.height, alignment: .leading)
        .templateCardBackground(cornerRadius: Self.cornerRadius, shadowRadius: 12)
        .overlay {
            RoundedRectangle(cornerRadius: themeStyle.corner.radius(Self.cornerRadius))
                .strokeBorder(Palette.accentStrong, lineWidth: 1.6)
                .glow(Palette.glow, radius: 10)
                .opacity(glowOpacity(item))
        }
        .contentShape(.rect)
    }
}

private extension HomeCustomizeCard {
    static let tileSize = CGSize(width: 116, height: 96)
    static let cornerRadius: CGFloat = 20
    static let textScale: CGFloat = 0.8
    static let shadowRoom: CGFloat = 32
    static let glowDuration: Duration = .milliseconds(1200)

    func value(for item: SetupItem) -> String {
        switch item {
        case .launchScreen: model.input.launchScreen.title
        case .theme: model.output.themeTitle
        case .appIcon: appIcon.input.current.title
        case .themeStyle: themeStyle.shortTextTitle
        case .themeLook: themeStyle.lookTitle
        default: ""
        }
    }

    func glowOpacity(_ item: SetupItem) -> Double {
        layout.glow[item] ?? 0
    }

    func take(_ item: SetupItem?) {
        guard let item else {
            return
        }

        glowing = nil
        glow(item)
    }

    func glow(_ item: SetupItem) {
        withAnimation(.easeOut(duration: 0.25)) {
            layout.glow = [item: 1]
        }
    }
}
