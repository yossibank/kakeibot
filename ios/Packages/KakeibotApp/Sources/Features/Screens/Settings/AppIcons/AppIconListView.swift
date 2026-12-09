import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct AppIconListView: View {
    @State private var hintModel: SettingsHintModel

    private let model: AppIconListModel

    public init(
        model: AppIconListModel,
        parts: ScreenParts
    ) {
        let hintModel = SettingsHintModel(parts: parts, screen: .appIcons)

        self.model = model
        _hintModel = State(initialValue: hintModel)
    }

    public var body: some View {
        VStack(spacing: SettingsSpacing.header) {
            SettingsBackHeader("アプリアイコン", hint: hint)

            SettingsIntroCard(
                systemImage: "app.badge",
                headline: ("ホーム画面のアイコンを", "好きな色にできます"),
                notes: [
                    .init("arrow.triangle.2.circlepath", "押すと、すぐに切り替わります"),
                    .init("circle.lefthalf.filled", "ライト用とダーク用から選べます")
                ],
                hint: hint
            )

            ScrollView {
                VStack(alignment: .leading, spacing: SettingsSpacing.section) {
                    section("ライト", isLight: true)
                    section("ダーク", isLight: false)
                }
                .padding(.vertical, Spacing.s)
            }
            .scrollIndicators(.hidden)
        }
        .settingsScreen(errorNotice: model.state.notices.error)
        .haptic(.selection, trigger: model.input.current)
    }
}

private extension AppIconListView {
    func section(
        _ title: String,
        isLight: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            SettingsSectionTitle(title)

            LazyVGrid(columns: Self.columns, spacing: Spacing.xl) {
                ForEach(choices(isLight: isLight), id: \.self) { choice in
                    AppIconTile(
                        choice: choice,
                        isCurrent: choice == model.input.current,
                        onSelect: {
                            model.perform {
                                await $0.select(choice)
                            }
                        }
                    )
                }
            }
        }
    }
}

private extension AppIconListView {
    static let columns = Array(
        repeating: GridItem(
            .flexible(),
            spacing: Spacing.m
        ),
        count: 3
    )

    var hint: SettingsFold {
        SettingsFold(\.hint, in: hintModel)
    }

    func choices(isLight: Bool) -> [AppIconChoice] {
        AppIconChoice.allCases.filter { $0.isLight == isLight }
    }
}
