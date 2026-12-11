import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct HomeSectionListView: View {
    @State private var model: HomeSectionListModel
    @State private var layout = Layout()

    @GestureState private var isPressing = false

    @Environment(\.themeStyle.corner) private var corner

    public init(model: HomeSectionListModel) {
        _model = State(initialValue: model)
    }

    public var body: some View {
        VStack(spacing: SettingsSpacing.header) {
            SettingsBackHeader("ホームに出すもの", hint: hint)

            SettingsIntroCard(
                systemImage: "rectangle.grid.1x2",
                headline: ("ホームに出すものと", "その順番を選べます"),
                notes: [
                    .init("list.number", "この順でホームに並びます"),
                    .arrange
                ],
                hint: hint
            )

            ScrollView {
                board
                    .padding(.vertical, Spacing.s)
            }
            .scrollIndicators(.hidden)
            .scrollDisabled(model.state.presented.dragging != nil)
        }
        .settingsScreen(errorNotice: model.state.notices.error)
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
            await model.load()
        }
    }
}

private extension HomeSectionListView {
    struct Layout {
        var translation: CGFloat = 0
    }
}

private extension HomeSectionListView {
    var board: some View {
        let slots = model.state.fields.layout.slots

        return VStack(spacing: 0) {
            ForEach(Array(slots.enumerated()), id: \.element) { index, slot in
                switch slot {
                case let .section(section):
                    row(section)
                        .overlay(alignment: .top) {
                            if index > 0,
                               slots[index - 1].section != nil,
                               model.state.presented.dragging?.section != section {
                                Hairline()
                                    .padding(.horizontal, Spacing.l)
                            }
                        }
                        .offset(y: offset(of: section))
                        .zIndex(layer(of: section))

                case .boundary:
                    boundary
                }
            }
        }
        .background(alignment: .top) {
            zones
        }
    }

    var zones: some View {
        let shownHeight = CGFloat(homeLayout.visible.count) * Self.rowHeight
        let hiddenHeight = CGFloat(hiddenCount + 1) * Self.rowHeight - Self.zoneGap

        return VStack(spacing: Self.zoneGap) {
            Color.clear
                .frame(height: shownHeight)
                .card()

            SettingsZoneFrame(color: Palette.subtext, fill: .clear)
                .frame(height: hiddenHeight)
        }
    }

    var boundary: some View {
        let isEmpty = hiddenCount == 0
        let title = isEmpty ? "ここに置くと非表示にできます" : "非表示のもの（\(hiddenCount)）"
        let alignment: Alignment = isEmpty ? .center : .leading

        return HStack(spacing: Spacing.s) {
            Image(systemName: "eye.slash")

            Text(title)
        }
        .textFont(.subheadline)
        .foregroundStyle(Palette.subtext)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.horizontal, Spacing.l)
        .padding(.top, Self.zoneGap)
        .frame(maxWidth: .infinity, alignment: alignment)
        .frame(height: Self.rowHeight)
    }

    func row(_ section: HomeSection) -> some View {
        let isHidden = model.state.fields.layout.isHidden(section)
        let opacity = isHidden ? Emphasis.medium.rawValue : 1
        let isDragging = model.state.presented.dragging?.section == section
        let scale = isDragging ? Self.liftScale : 1

        return HStack(spacing: Spacing.m) {
            HomeSectionPreview(section: section)
                .opacity(opacity)

            Text(section.title)
                .textFont(.subheadline)
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .opacity(opacity)

            Spacer(minLength: 0)

            Image(systemName: "line.3.horizontal")
                .sansFont(.callout)
                .foregroundStyle(Palette.hint)
        }
        .padding(.horizontal, Spacing.l)
        .frame(height: Self.rowHeight)
        .background {
            if isDragging {
                zoneShape
                    .fill(Palette.panel)
                    .shadow(color: Palette.shadow, radius: 12, y: 4)
            }
        }
        .scaleEffect(scale)
        .contentShape(.rect)
        .gesture(dragGesture(section))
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
    static let zoneGap: CGFloat = 16
    static let liftScale: CGFloat = 1.02

    var homeLayout: HomeLayout {
        model.state.fields.layout
    }

    var hiddenCount: Int {
        homeLayout.order.count - homeLayout.visible.count
    }

    var zoneShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.l))
    }

    var hint: SettingsFold {
        SettingsFold(\.hint, in: model)
    }

    func offset(of section: HomeSection) -> CGFloat {
        guard
            let dragging = model.state.presented.dragging,
            dragging.section == section,
            let index = homeLayout.slots.firstIndex(of: .section(section))
        else {
            return 0
        }

        return layout.translation - CGFloat(index - dragging.start) * Self.rowHeight
    }

    func layer(of section: HomeSection) -> Double {
        model.state.presented.dragging?.section == section ? 1 : 0
    }

    func startDragging(_ section: HomeSection) {
        guard model.state.presented.dragging == nil else {
            return
        }

        layout.translation = 0

        withAnimation(.snappy) {
            model.startDragging(section)
        }
    }

    func moveDragging(by translation: CGFloat) {
        let steps = Int((translation / Self.rowHeight).rounded())

        layout.translation = translation

        withAnimation(.snappy) {
            model.moveDragging(bySlots: steps)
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
            HomeSectionListView(model: HomeSectionListModel(parts: parts))
        }
    }
}
