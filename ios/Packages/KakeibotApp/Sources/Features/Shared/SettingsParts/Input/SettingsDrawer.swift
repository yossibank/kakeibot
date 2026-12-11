import Core
import DesignSystem
import SwiftUI

struct SettingsDrawer<Content: View>: View {
    @Environment(\.themeStyle.corner) private var corner

    private let title: String
    private let showsDone: Bool
    private let onDone: () -> Void
    private let content: Content

    init(
        _ title: String,
        showsDone: Bool = true,
        onDone: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.showsDone = showsDone
        self.onDone = onDone
        self.content = content()
    }

    var body: some View {
        VStack(spacing: Spacing.m) {
            HStack {
                SectionTitle(title)

                Spacer()

                if showsDone {
                    RingButton(
                        systemImage: "checkmark",
                        style: .prominent,
                        action: onDone
                    )
                }
            }

            content
        }
        .geometryGroup()
        .padding(.horizontal, Spacing.l)
        .padding(.top, Spacing.m)
        .padding(.bottom, Spacing.m)
        .background {
            shape
                .fill(Palette.panel)
                .overlay {
                    shape
                        .stroke(Palette.accent.opacity(.muted), lineWidth: 1)
                }
        }
        .padding(.horizontal, Spacing.m)
        .padding(.bottom, Spacing.s)
    }
}

private extension SettingsDrawer {
    var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.xxxl))
    }
}

extension View {
    func settingsDrawerLayer<Item>(
        item: Item?,
        onDismiss: @escaping () -> Void,
        @ViewBuilder drawer: (Item) -> some View
    ) -> some View {
        ZStack(alignment: .bottom) {
            self

            if let item {
                Scrim(.drawer)
                    .ignoresSafeArea()
                    .onTapGesture(perform: onDismiss)
                    .transition(.opacity)
                    .zIndex(1)

                drawer(item)
                    .transition(.settingsDrawer)
                    .zIndex(1)
            }
        }
    }
}

extension AnyTransition {
    static var settingsDrawer: AnyTransition {
        .move(edge: .bottom).combined(with: .opacity)
    }
}
