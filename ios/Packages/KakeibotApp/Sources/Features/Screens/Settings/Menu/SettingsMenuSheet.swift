import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct SettingsMenuSheet: View {
    @State var model: SettingsMenuModel
    @State var weekStart: SettingsMenuValueModel<Weekday>
    @State var recordReset: SettingsMenuResetModel

    #if DEBUG
    @State var sample: SettingsMenuSampleModel
    #endif

    @Environment(\.contactSender) var contactSender
    @Environment(\.isPro) var isPro
    @Environment(\.notificationPermission) var permission
    @Environment(\.openURL) var openURL
    @Environment(\.proStore) var proStore
    @Environment(\.scenePhase) var scenePhase
    @Environment(\.syncCloud) var syncCloud
    @Environment(\.themeStyle) var themeStyle

    let parts: ScreenParts
    let today: LocalDate
    let appIcon: AppIconListModel

    public init(
        parts: ScreenParts,
        today: LocalDate,
        appIcon: AppIconListModel
    ) {
        let model = SettingsMenuModel(parts: parts)

        _model = State(initialValue: model)
        _weekStart = State(initialValue: model.weekStartModel())
        _recordReset = State(initialValue: SettingsMenuResetModel(parts: parts))

        #if DEBUG
        _sample = State(initialValue: model.sampleModel())
        #endif

        self.parts = parts
        self.today = today
        self.appIcon = appIcon
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.l) {
                SettingsBackHeader("設定")
                    .environment(\.isSettingsSheetRoot, true)

                sections
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.top, Spacing.l)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .backdrop()
            .toolbar(.hidden, for: .navigationBar)
        }
        .errorBanner(weekStart.state.notices.error)
        .errorBanner(recordReset.state.notices.error)
        .confirmation(
            isPresented: Bindable(recordReset.state).presented.prompt[.deleteAll],
            systemImage: "trash",
            title: "記録をすべて削除しますか",
            message: recordReset.output.message(isSyncing: model.input.syncStatus.isEnabled),
            keepTitle: "やめる",
            confirmTitle: "削除する"
        ) {
            recordReset.perform {
                await $0.deleteAll()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                model.perform { [permission] in
                    await $0.loadAuthorization(permission)
                }
            }
        }
        .task {
            await model.run()
        }
        .task {
            await weekStart.load()
        }
        .task {
            await model.loadAuthorization(permission)
        }
    }
}

extension SettingsMenuSheet {
    var versionText: some View {
        Text("かけいぼっと \(Bundle.main.shortVersion)")
            .textFont(.caption2)
            .monospacedDigit()
            .foregroundStyle(Palette.hint)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
    }

    func section(
        _ title: String,
        @ViewBuilder rows: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            sectionTitle(title)

            VStack(spacing: 0) {
                rows()
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Spacing.l)
            .card()
        }
    }

    func sectionTitle(_ title: String) -> some View {
        SectionTitle(title)
            .padding(.leading, Spacing.s)
    }

    func pickerRow(
        _ title: String,
        systemImage: String,
        @ViewBuilder picker: () -> some View
    ) -> SettingsMenuPickerRow<some View> {
        SettingsMenuPickerRow(title, systemImage: systemImage, picker: picker())
    }

    func row(
        _ title: String,
        systemImage: String,
        value: String? = nil,
        shortValue: String? = nil,
        tint: Color? = nil,
        trailingImage: String = "chevron.right"
    ) -> SettingsMenuRow<SettingsMenuRowText?> {
        let accessory = value.map { SettingsMenuRowText(value: $0, shortValue: shortValue) }

        return SettingsMenuRow(
            title,
            systemImage: systemImage,
            tint: tint,
            trailingImage: trailingImage,
            accessory: accessory
        )
    }

    func row(
        _ title: String,
        systemImage: String,
        tint: Color? = nil,
        trailingImage: String = "chevron.right",
        @ViewBuilder accessory: () -> some View
    ) -> SettingsMenuRow<some View> {
        SettingsMenuRow(
            title,
            systemImage: systemImage,
            tint: tint,
            trailingImage: trailingImage,
            accessory: accessory()
        )
    }
}

private extension SettingsMenuSheet {
    var sections: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                recordSection

                budgetSection

                if model.input.usesFun == true {
                    funSection
                }

                homeSection

                lookSection

                dataSection

                aboutSection

                proSection

                #if DEBUG
                sampleSection
                #endif

                versionText
                    .padding(.top, Spacing.s)
            }
            .padding(.bottom, Spacing.xxl)
        }
        .scrollIndicators(.hidden)
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        let today = LocalDate(Date(), in: .current)

        SettingsMenuSheet(
            parts: parts,
            today: today,
            appIcon: AppIconListModel()
        )
    }
}
