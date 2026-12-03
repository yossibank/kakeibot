import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var showsStoreLink: Bool {
        isInputting && !items.output.isStoring && draft.editing == nil
    }

    var stepRail: some View {
        HStack(spacing: 8) {
            ForEach(EntryItemModel.Step.allCases, id: \.self) { step in
                let isCurrent = step == items.state.presented.step

                if step != .store {
                    Image(systemName: "chevron.right")
                        .sansFont(.micro)
                        .foregroundStyle(Palette.hint)
                }

                Text(Self.title(of: step))
                    .textFont(size: .micro, weight: .medium)
                    .foregroundStyle(isCurrent ? Palette.accentStrong : Palette.hint)
            }
        }
        .frame(maxWidth: .infinity)
    }

    var storeStrip: some View {
        HStack(spacing: 12) {
            Text("レシートの上に店名を入れます")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                showName()
            } label: {
                HStack(spacing: 4) {
                    Text(model.state.fields.store.isEmpty ? "とばす" : "次へ")
                        .textFont(.subheadline, weight: .bold)

                    Image(systemName: "arrow.right")
                        .sansFont(.small, weight: .bold)
                }
                .padding(.horizontal, 20)
                .frame(minHeight: Self.stripHeight)
                .goldBackground()
            }
            .buttonStyle(.plain)
        }
    }

    var keyboardCall: some View {
        Button {
            refocus()
        } label: {
            Label("キーボードを出す", systemImage: "keyboard")
                .textFont(.subheadline, weight: .bold)
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, 24)
                .frame(minHeight: 48)
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.outline, lineWidth: 1)
                }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .padding(.top, 24)
    }

    var closeMark: some View {
        Button {
            closeSlip()
        } label: {
            Image(systemName: "xmark")
                .sansFont(.micro, weight: .bold)
                .foregroundStyle(Palette.accentStrong)
                .frame(width: Self.markSize, height: Self.markSize)
                .background(Palette.lit.opacity(.soft), in: .circle)
                .tapArea(12)
        }
        .buttonStyle(.plain)
    }

    var storeLink: some View {
        Button {
            showStore()
        } label: {
            HStack(spacing: 4) {
                Text(model.state.fields.store.isEmpty ? "店名を入れる" : model.state.fields.store)
                    .lineLimit(1)

                Image(systemName: "pencil")
            }
            .textFont(.caption2)
            .foregroundStyle(Palette.accent)
            .tapArea(8)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 64)
    }

    static func title(of step: EntryItemModel.Step) -> String {
        switch step {
        case .store: "店名"
        case .name: "品名"
        case .amount: "金額"
        }
    }

    func followStep() {
        guard isInputting else {
            if focus == .name {
                focus = nil
            }

            return
        }

        switch items.state.presented.step {
        case .store: focus = .store
        case .name: focus = .name
        case .amount: focus = nil
        }
    }

    func refocus() {
        focus = nil
        items.callKeyboard()
    }

    func showName() {
        withAnimation(.snappy) {
            items.showName()
        }
    }

    func showStore() {
        withAnimation(.snappy) {
            items.showStore()
        }
    }
}
