import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct WidgetGuideStage: View {
    @Environment(\.themeStyle.corner) var corner

    let place: WidgetGuidePlace
    let widget: WidgetGuideWidget
    let size: WidgetGuideSize

    var body: some View {
        FeatureArtCanvas(width: width, height: height) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(Spacing.m)
        .background(wallpaper, in: .rect(cornerRadius: Radius.xxxl))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.xxxl)
                .stroke(Palette.outline, lineWidth: 1)
        }
    }
}

extension WidgetGuideStage {
    struct Tile: Hashable {
        let glyph: Icon.Glyph
        let color: String
        let name: String
        let detail: String
        let amount: Int?
    }

    struct Record: Hashable {
        let glyph: Icon.Glyph
        let color: String
        let title: String
        let detail: String
        let amount: Int
    }
}

extension WidgetGuideStage {
    static let homeWidth: CGFloat = 364
    static let width: CGFloat = 338
    static let widgetHeight: CGFloat = 170
    static let largeHeight: CGFloat = 382
    static let appSize: CGFloat = 62
    static let widgetRadius: CGFloat = 22
    static let tileRadius: CGFloat = 12
    static let markSize: CGFloat = 20
    static let night = Color(red: 0.13, green: 0.14, blue: 0.16)
    static let nightTop = Color(red: 0.27, green: 0.29, blue: 0.33)

    static let tiles = [
        Tile(glyph: .cafe, color: "#E07A5F", name: "コーヒー", detail: "カフェ・財布", amount: 450),
        Tile(glyph: .food, color: "#E07A5F", name: "お昼", detail: "食費・財布", amount: 800),
        Tile(glyph: .transit, color: "#3D5A80", name: "電車", detail: "交通・カード", amount: 220),
        Tile(glyph: .cart, color: "#81B29A", name: "買い物", detail: "日用品・カード", amount: nil),
        Tile(glyph: .book, color: "#9C6ADE", name: "本", detail: "趣味・カード", amount: 1500),
        Tile(glyph: .fitness, color: "#6CBF84", name: "ジム", detail: "健康・銀行", amount: 800)
    ]

    static let records = [
        Record(glyph: .food, color: "#E07A5F", title: "食費", detail: "お昼・財布", amount: 800),
        Record(glyph: .cafe, color: "#E07A5F", title: "カフェ", detail: "コーヒー・財布", amount: 450)
    ]

    static let apps = [
        "calendar",
        "camera",
        "map",
        "music.note"
    ]

    static let controls = [
        "airplane",
        "wifi",
        "flashlight.off.fill",
        "timer",
        "camera",
        "moon.fill",
        "plus.forwardslash.minus"
    ]

    var control: some View {
        Grid(horizontalSpacing: 14, verticalSpacing: 14) {
            GridRow {
                ForEach(Self.controls.prefix(4), id: \.self) { symbol in
                    controlButton(symbol)
                }
            }

            GridRow {
                ForEach(Self.controls.suffix(3), id: \.self) { symbol in
                    controlButton(symbol)
                }

                VStack(spacing: Spacing.xs) {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(Self.night)
                        .frame(width: 62, height: 62)
                        .background(.white, in: Circle())
                        .overlay {
                            Circle()
                                .stroke(.white.opacity(.medium), lineWidth: 2)
                                .padding(-5)
                        }

                    Text("記録する")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
        }
    }

    var lockScreen: some View {
        VStack(spacing: Spacing.xs) {
            Label(
                "今月あと \(Yen.text(FeatureArtSample.remaining))",
                systemImage: "yensign.circle"
            )
            .font(.system(size: 13, weight: .semibold))
            .monospacedDigit()
            .opacity(0.85)

            Text("9:41")
                .font(.system(size: 76, weight: .semibold, design: .rounded))
                .monospacedDigit()

            HStack(spacing: Spacing.m) {
                lockCircle

                lockRectangle
            }
            .padding(.top, Spacing.xs)
        }
        .foregroundStyle(.white)
    }

    var lockCircle: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(.muted), lineWidth: 6)

            Circle()
                .trim(from: 0, to: 0.62)
                .stroke(.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))

            VStack(spacing: 0) {
                Text("あと")
                    .font(.system(size: 9))

                Text("4.2万")
                    .font(.system(size: 15, weight: .bold))
                    .monospacedDigit()
            }
        }
        .padding(Spacing.xs)
        .frame(width: 72, height: 72)
        .background(.white.opacity(.subtle), in: Circle())
    }

    var lockRectangle: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .firstTextBaseline) {
                Text("今月あといくら")
                    .font(.system(size: 12))

                Spacer(minLength: 4)

                Text("あと 12 日")
                    .font(.system(size: 10))
                    .opacity(0.7)
            }

            Text(Yen.text(FeatureArtSample.remaining))
                .font(.system(size: 22, weight: .bold))
                .monospacedDigit()

            Text("今日の支出 \(Yen.text(FeatureArtSample.todayExpense))")
                .font(.system(size: 11))
                .monospacedDigit()
                .opacity(0.7)
        }
        .padding(.horizontal, Spacing.m)
        .frame(width: 176, height: 72)
        .background(.white.opacity(.subtle), in: .rect(cornerRadius: Radius.l))
    }

    static func icon(
        _ glyph: Icon.Glyph,
        color: String
    ) -> Icon {
        Icon(
            emoji: nil,
            text: nil,
            glyph: glyph,
            color: color,
            createdAt: .distantPast,
            updatedAt: .distantPast
        )
    }
}

private extension WidgetGuideStage {
    @ViewBuilder
    var content: some View {
        switch place {
        case .home:
            switch (widget, size) {
            case (.budget, .small):
                budgetSmall

            case (.budget, _):
                budget

            case (.quickRecord, .large):
                quickRecordLarge

            case (.quickRecord, _):
                quickRecord

            case (.calendar, .small):
                calendarSmall

            case (.calendar, .medium):
                calendarMedium

            case (.calendar, .large):
                calendarLarge
            }

        case .lockScreen:
            lockScreen

        case .control:
            control
        }
    }

    func controlButton(_ symbol: String) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: symbol)
                .font(.system(size: 20))
                .foregroundStyle(.white.opacity(.strong))
                .frame(width: 62, height: 62)
                .background(.white.opacity(.subtle), in: Circle())

            Text(" ")
                .font(.system(size: 11))
        }
    }
}

private extension WidgetGuideStage {
    var width: CGFloat {
        place == .home ? Self.homeWidth : Self.width
    }

    var height: CGFloat {
        switch place {
        case .home: size == .large ? Self.largeHeight : Self.widgetHeight
        case .lockScreen: 236
        case .control: 214
        }
    }

    var wallpaper: AnyShapeStyle {
        switch place {
        case .home:
            AnyShapeStyle(
                LinearGradient(
                    colors: [Palette.lit.opacity(.soft), Palette.lit.opacity(.faint)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

        case .lockScreen, .control:
            AnyShapeStyle(
                LinearGradient(
                    colors: [Self.nightTop, Self.night],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
}
