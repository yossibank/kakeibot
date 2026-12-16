import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct HomeSectionListView: View {
    @State private var model: HomeSectionListModel
    @State private var layout = Layout()

    @GestureState private var isPressing = false

    private let appIcon: AppIconListModel

    public init(
        parts: ScreenParts,
        today: LocalDate,
        appIcon: AppIconListModel
    ) {
        let model = HomeSectionListModel(
            parts: parts,
            today: today,
            newsVersion: WhatsNewRelease.latestVersion
        )

        self.init(
            model: model,
            appIcon: appIcon
        )
    }

    init(
        model: HomeSectionListModel,
        appIcon: AppIconListModel
    ) {
        _model = State(initialValue: model)
        self.appIcon = appIcon
    }

    public var body: some View {
        VStack(spacing: SettingsSpacing.header) {
            SettingsBackHeader("ホームに出すもの", hint: hint)

            SettingsIntroCard(
                systemImage: "rectangle.grid.1x2",
                headline: ("ホームに出すものと", "その順番を選べます"),
                notes: [
                    .init("list.number", "上から順に、ホームに並びます"),
                    .init("hand.draw", "長押しで持ち上げて、並べ替えます"),
                    .init("minus.circle", "− でしまい、＋ でホームに戻します")
                ],
                hint: hint
            )

            ScrollView {
                board
                    .padding(.vertical, Spacing.m)
            }
            .scrollIndicators(.hidden)
            .scrollDisabled(model.state.presented.dragging != nil)
        }
        .settingsScreen(errorNotice: model.state.notices.error)
        .errorBanner(model.state.homeErrorNotice)
        .animation(.snappy, value: model.state.fields.layout)
        .transaction(value: model.input.saved.isSettled) { transaction in
            transaction.disablesAnimations = true
        }
        .haptic(.selection, trigger: model.state.fields.layout)
        .onChange(of: isPressing) { _, isPressing in
            if !isPressing {
                finishDragging()
            }
        }
        .task {
            await model.run()
        }
    }
}

private extension HomeSectionListView {
    struct Layout {
        var translation: CGFloat = 0
        var startTop: CGFloat = 0
        var heights: [HomeSection: CGFloat] = [:]
    }
}

private extension HomeSectionListView {
    var board: some View {
        VStack(spacing: Spacing.xl) {
            VStack(spacing: Self.cardSpacing) {
                ForEach(Array(homeLayout.visible.enumerated()), id: \.element) { index, section in
                    liveCard(section, index: index)
                }
            }

            tray
        }
    }

    var tray: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: Spacing.s) {
                Image(systemName: "tray")

                Text(trayTitle)
            }
            .textFont(.subheadline)
            .foregroundStyle(Palette.subtext)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, Spacing.l)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: Self.rowHeight)

            ForEach(hiddenSections) { section in
                hiddenRow(section)
                    .topHairline()
            }
        }
        .background {
            SettingsZoneFrame(color: Palette.subtext, fill: .clear)
        }
    }

    func liveCard(
        _ section: HomeSection,
        index: Int
    ) -> some View {
        let isDragging = model.state.presented.dragging?.section == section
        let scale = isDragging ? Self.liftScale : 1
        let shadow = isDragging ? Palette.shadow : .clear
        let tilt = wiggle(at: index, isDragging: isDragging)

        return HomeSectionCardLayout(scale: Self.cardScale) {
            HomeView(
                model: model.state.submodels.home,
                setup: model.state.submodels.setup,
                appIcon: appIcon,
                isSheetOpen: false,
                card: section,
                onAction: { _ in }
            )
            .allowsHitTesting(false)
            .scaleEffect(Self.cardScale, anchor: .topLeading)
        }
        .clipShape(Rectangle().inset(by: -Self.screenMargin))
        .overlay(alignment: .topLeading) {
            if homeLayout.canHide(section), model.state.presented.dragging == nil {
                hideButton(section)
            }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            layout.heights[section] = height
        }
        .phaseAnimator([1.0, -1.0]) { content, phase in
            content.rotationEffect(.degrees(phase * tilt))
        } animation: { _ in
            .easeInOut(duration: Self.wiggleDuration)
        }
        .scaleEffect(scale)
        .shadow(color: shadow, radius: 16, y: 8)
        .offset(y: offset(of: section))
        .zIndex(layer(of: section))
        .contentShape(.rect)
        .gesture(dragGesture(section))
    }

    func hideButton(_ section: HomeSection) -> some View {
        Button {
            setHidden(section, true)
        } label: {
            Image(systemName: "minus")
                .sansFont(.footnote, weight: .bold)
                .foregroundStyle(Palette.panel)
                .frame(width: Self.badgeSize, height: Self.badgeSize)
                .background(Palette.subtext, in: .circle)
                .shadow(color: Palette.softShadow, radius: 2, y: 1)
        }
        .buttonStyle(.plain)
        .offset(x: -Spacing.s, y: -Spacing.s)
        .tapArea(Spacing.s)
    }

    func hiddenRow(_ section: HomeSection) -> some View {
        HStack(spacing: Spacing.m) {
            HomeSectionPreview(section: section)
                .opacity(Emphasis.medium.rawValue)

            Text(section.title)
                .textFont(.subheadline)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)

            Button {
                setHidden(section, false)
            } label: {
                Image(systemName: "plus")
                    .sansFont(.footnote, weight: .bold)
                    .foregroundStyle(Palette.panel)
                    .frame(width: Self.badgeSize, height: Self.badgeSize)
                    .background(Palette.accent, in: .circle)
            }
            .buttonStyle(.plain)
            .tapArea(Spacing.m)
        }
        .padding(.horizontal, Spacing.l)
        .frame(height: Self.rowHeight)
    }

    func dragGesture(_ section: HomeSection) -> some Gesture {
        LongPressGesture(minimumDuration: 0.2)
            .sequenced(before: DragGesture(minimumDistance: 0, coordinateSpace: .global))
            .updating($isPressing) { _, isPressing, _ in
                isPressing = true
            }
            .onChanged { value in
                switch value {
                case .first(true):
                    startDragging(section)

                case let .second(true, drag?):
                    startDragging(section)
                    moveDragging(by: drag.translation.height)

                default:
                    break
                }
            }
            .onEnded { _ in
                finishDragging()
            }
    }
}

private extension HomeSectionListView {
    static let rowHeight: CGFloat = 56
    static let cardScale: CGFloat = 0.8
    static let cardSpacing = Spacing.m
    static let screenMargin = Spacing.l * cardScale
    static let liftScale: CGFloat = 1.05
    static let badgeSize: CGFloat = 24
    static let wiggleAngle = 0.6
    static let wiggleDuration = 0.14

    var homeLayout: HomeLayout {
        model.state.fields.layout
    }

    var hiddenSections: [HomeSection] {
        homeLayout.order.filter(homeLayout.isHidden)
    }

    var trayTitle: String {
        guard !hiddenSections.isEmpty else {
            return "− でしまったカードが、ここに入ります"
        }

        return "しまったもの（\(hiddenSections.count)）"
    }

    var hint: SettingsFold {
        SettingsFold(\.hint, in: model)
    }

    func wiggle(
        at index: Int,
        isDragging: Bool
    ) -> Double {
        guard !isDragging else {
            return 0
        }

        return index.isMultiple(of: 2) ? Self.wiggleAngle : -Self.wiggleAngle
    }

    func height(of section: HomeSection) -> CGFloat {
        layout.heights[section] ?? 0
    }

    func top(of section: HomeSection) -> CGFloat {
        homeLayout.visible
            .prefix { $0 != section }
            .reduce(0) { $0 + height(of: $1) + Self.cardSpacing }
    }

    func nearestSlot(
        to top: CGFloat,
        skipping section: HomeSection
    ) -> Int {
        let others = homeLayout.visible.filter { $0 != section }

        let tops = others.reduce(into: [CGFloat(0)]) { tops, other in
            tops.append((tops.last ?? 0) + height(of: other) + Self.cardSpacing)
        }

        let distances = tops.map { abs($0 - top) }

        return distances.indices.min { distances[$0] < distances[$1] } ?? 0
    }

    func offset(of section: HomeSection) -> CGFloat {
        guard model.state.presented.dragging?.section == section else {
            return 0
        }

        return layout.startTop + layout.translation - top(of: section)
    }

    func layer(of section: HomeSection) -> Double {
        model.state.presented.dragging?.section == section ? 1 : 0
    }

    func setHidden(
        _ section: HomeSection,
        _ isHidden: Bool
    ) {
        guard model.state.presented.dragging == nil else {
            return
        }

        withAnimation(.snappy) {
            model.setHidden(section, isHidden)
        }

        model.perform {
            await $0.save()
        }
    }

    func startDragging(_ section: HomeSection) {
        guard model.state.presented.dragging == nil else {
            return
        }

        layout.translation = 0
        layout.startTop = top(of: section)

        withAnimation(.snappy) {
            model.startDragging(section)
        }
    }

    func moveDragging(by translation: CGFloat) {
        guard let dragging = model.state.presented.dragging else {
            return
        }

        let slot = nearestSlot(to: layout.startTop + translation, skipping: dragging.section)

        layout.translation = translation

        withAnimation(.snappy) {
            model.moveDragging(bySlots: slot - dragging.start)
        }
    }

    func finishDragging() {
        guard model.state.presented.dragging != nil else {
            return
        }

        withAnimation(.snappy) {
            model.finishDragging()
            layout.translation = 0
        }

        model.perform {
            await $0.save()
        }
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        NavigationStack {
            HomeSectionListView(
                parts: parts,
                today: LocalDate(Date(), in: .current),
                appIcon: AppIconListModel()
            )
        }
    }
}
