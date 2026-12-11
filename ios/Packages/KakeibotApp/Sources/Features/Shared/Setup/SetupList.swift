import DesignSystem
import FeatureModels
import SwiftUI

public struct SetupList: View {
    private let items: [SetupItem]
    private let model: SetupModel
    private let onOpen: (SetupItem) -> Void

    public init(
        _ items: [SetupItem],
        model: SetupModel,
        onOpen: @escaping (SetupItem) -> Void
    ) {
        self.items = items
        self.model = model
        self.onOpen = onOpen
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(items) { item in
                if item != items.first {
                    Hairline()
                }

                Button {
                    onOpen(item)
                } label: {
                    row(item)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

private extension SetupList {
    func row(_ item: SetupItem) -> some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: item.systemImage)
                .sansFont(.callout, weight: .light)
                .foregroundStyle(Palette.accent)
                .frame(width: 22)

            Text(item.title)
                .textFont(.subheadline)
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer()

            if model.output.isDone(item) {
                Image(systemName: "checkmark")
                    .sansFont(.footnote, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .transition(.scale.combined(with: .opacity))
            }

            DisclosureMark()
        }
        .frame(minHeight: 48)
        .contentShape(.rect)
        .animation(.snappy, value: model.output.isDone(item))
    }
}
