import Core
import DesignSystem
import SwiftUI

public struct HomeTemplateOrderMenu: View {
    @Binding private var selection: TemplateOrder

    private let anchor: CGRect
    private let onClose: () -> Void

    public init(
        selection: Binding<TemplateOrder>,
        anchor: CGRect,
        onClose: @escaping () -> Void
    ) {
        _selection = selection

        self.anchor = anchor
        self.onClose = onClose
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                Scrim(.menu)
                    .onTapGesture(perform: onClose)

                MenuPanel(width: Self.width) {
                    MenuHeader("並べ替え") {
                        Image(systemName: "arrow.up.arrow.down")
                            .sansFont(.footnote, weight: .light)
                    }

                    ForEach(TemplateOrder.allCases) { order in
                        MenuDivider()

                        MenuRow(
                            order.title,
                            note: order.note,
                            systemImage: order.systemImage,
                            isSelected: order == selection
                        ) {
                            choose(order)
                        }
                    }
                }
                .offset(
                    x: panelX(in: proxy.size.width),
                    y: anchor.maxY + 6
                )
            }
        }
        .ignoresSafeArea()
    }
}

private extension HomeTemplateOrderMenu {
    static let width: CGFloat = 248
    static let inset: CGFloat = 16

    func panelX(in width: CGFloat) -> CGFloat {
        MenuPlacement.trailingX(
            of: anchor,
            panelWidth: Self.width,
            in: width,
            inset: Self.inset
        )
    }

    func choose(_ order: TemplateOrder) {
        selection = order
        onClose()
    }
}

public extension TemplateOrder {
    var title: String {
        switch self {
        case .manual: "並べた順"
        case .frequent: "よく使う順"
        case .category: "カテゴリ順"
        case .amount: "金額が大きい順"
        case .name: "名前順"
        }
    }

    var note: String? {
        switch self {
        case .manual: "設定で並べ替えられます"
        case .frequent: "この \(Self.frequentDays) 日に記録した回数の順です"
        case .category, .amount, .name: nil
        }
    }

    var systemImage: String {
        switch self {
        case .manual: "line.3.horizontal"
        case .frequent: "flame"
        case .category: "square.grid.2x2"
        case .amount: "yensign"
        case .name: "textformat"
        }
    }
}
