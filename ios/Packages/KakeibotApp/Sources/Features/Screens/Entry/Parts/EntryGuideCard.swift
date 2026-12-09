import DesignSystem
import SwiftUI

struct EntryGuideCard: View {
    @State private var layout = Layout()

    var onConfirm: (() -> Void)?
    var hidesNext: Binding<Bool>?

    let guide: Guide
    let onClose: () -> Void

    var body: some View {
        ZStack {
            Scrim(.modal)
                .ignoresSafeArea()
                .onTapGesture(perform: onClose)

            VStack(spacing: Spacing.l) {
                SheetTitle(guide.title)

                EntryReceiptRule(style: .dashed)

                VStack(alignment: .leading, spacing: Spacing.l) {
                    ForEach(guide.steps, id: \.title) { step in
                        stepRow(step)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                EntryReceiptRule(style: .double)

                if let hidesNext {
                    hideCheck(hidesNext)
                }

                PrimaryButton(guide.buttonTitle, action: onConfirm ?? onClose)
            }
            .padding(.horizontal, Spacing.xxl)
            .padding(.top, 32)
            .padding(.bottom, 28)
            .frame(maxWidth: Self.maxWidth)
            .background {
                EntryReceiptShape(tooth: 12, hasTopEdge: true)
                    .fill(Palette.card)
                    .shadow(color: Palette.shadow.opacity(0.5), radius: 30, y: 14)
            }
            .padding(.horizontal, Spacing.xxl)
            .scaleEffect(layout.scale)
        }
        .transition(.opacity)
        .onAppear {
            withAnimation(.snappy(duration: 0.25)) {
                layout.scale = 1
            }
        }
    }
}

extension EntryGuideCard {
    struct Guide {
        let title: String
        let steps: [Step]
        let buttonTitle: String
    }

    struct Step {
        let systemImage: String
        let title: String
        let detail: String

        var art: EntryReceiptArt.Kind?
    }
}

private extension EntryGuideCard {
    struct Layout {
        var scale: CGFloat = 0.94
    }
}

private extension EntryGuideCard {
    func stepRow(_ step: Step) -> some View {
        HStack(alignment: step.art == nil ? .top : .center, spacing: Spacing.m) {
            stepMark(step)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(step.title)
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(Palette.accentStrong)

                Text(step.detail)
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    func hideCheck(_ hidesNext: Binding<Bool>) -> some View {
        let symbol = hidesNext.wrappedValue ? "checkmark.square.fill" : "square"

        return Button {
            hidesNext.wrappedValue.toggle()
        } label: {
            HStack(spacing: Spacing.s) {
                Image(systemName: symbol)
                    .foregroundStyle(Palette.accent)

                Text("次から表示しない")
                    .foregroundStyle(Palette.subtext)
            }
            .textFont(.footnote)
            .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    func stepMark(_ step: Step) -> some View {
        if let art = step.art {
            EntryReceiptArt(kind: art)
        } else {
            Image(systemName: step.systemImage)
                .sansFont(.caption, weight: .semibold)
                .foregroundStyle(Palette.accent)
                .frame(width: Self.markSize, height: Self.markSize)
                .overlay {
                    Circle()
                        .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
                }
        }
    }
}

private extension EntryGuideCard {
    static let maxWidth: CGFloat = 340
    static let markSize: CGFloat = 32
}

extension EntryGuideCard.Guide {
    static let items = Self(
        title: "品目の使い方",
        steps: [
            .init(
                systemImage: "plus",
                title: "追加",
                detail: "「品目を追加」を押し、①に品名を打って「次へ」。②に単価を打って「追加」します。終える時は、右上の「完了」を押します。"
            ),
            .init(
                systemImage: "hand.tap",
                title: "変更",
                detail: "品目を押すと、その行の単価と数量を直せます。品名を押すと、品名に戻ります。"
            ),
            .init(
                systemImage: "arrow.left",
                title: "削除",
                detail: "品目を左に滑らせるか、変更中のごみ箱で消します。右上の矢印で、消した順に戻せます。"
            ),
            .init(
                systemImage: "tag",
                title: "値引・税率",
                detail: "「値引」で値引の行にします。税率は、入れている行の税込・8%・10% で選びます。"
            ),
            .init(systemImage: "equal", title: "調整", detail: "差額が出た時は、合計を品目の合計にそろえます。")
        ],
        buttonTitle: "分かりました"
    )

    static let receipt = Self(
        title: "レシートの撮り方",
        steps: [
            .init(
                systemImage: "rectangle.portrait",
                title: "平らな所に置く",
                detail: "折れやしわを伸ばし、机などに置いて撮ります。",
                art: .flat
            ),
            .init(
                systemImage: "sun.max",
                title: "明るい所で撮る",
                detail: "影や光の反射が文字に掛からないようにします。",
                art: .bright
            ),
            .init(
                systemImage: "viewfinder",
                title: "1 枚ずつ端まで",
                detail: "上から下まで枠に収めます。長いレシートは、縦に何枚かに分けて撮れます。",
                art: .edges
            )
        ],
        buttonTitle: "撮る"
    )
}

#Preview("品目") {
    EntryGuideCard(guide: .items) {}
        .background(Palette.background)
}

#Preview("撮り方") {
    EntryGuideCard(onConfirm: {}, hidesNext: .constant(false), guide: .receipt) {}
        .background(Palette.background)
}
