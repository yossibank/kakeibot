import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension ReviewClosingView {
    struct GoodItem: Identifiable {
        let id: String
        let systemImage: String
        let title: String
        let detail: String
        let value: String
    }
}

extension ReviewClosingView {
    var goodItems: [GoodItem] {
        let less = content.rows
            .filter { $0.row.tone == .less }
            .prefix(Self.goodLimit)
            .map { item in
                GoodItem(
                    id: item.name,
                    systemImage: "arrow.down",
                    title: "\(item.name)が少なめ",
                    detail: "平均 \(ReviewYen.text(item.row.average)) → \(ReviewYen.text(item.row.amount))",
                    value: ReviewYen.signed(item.row.difference)
                )
            }

        guard content.budgetStreak >= 2 else {
            return less
        }

        let budget = GoodItem(
            id: "budget",
            systemImage: "star",
            title: "\(content.budgetStreak) \(periodsUnit)つづけて予算の中",
            detail: "\(name)まで続いています",
            value: ""
        )

        return less + [budget]
    }

    var compareCard: some View {
        let scale = compareScale

        return VStack(alignment: .leading, spacing: Spacing.m) {
            ReviewReportTitle(title: "いつもと比べる")

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("\(content.averagePeriods) \(periodsUnit)の平均と")
                    .displayFont(.title3, weight: .bold)
                    .foregroundStyle(Palette.text)

                Text("◆ が平均、● が\(name)です")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
            }

            VStack(spacing: 0) {
                ForEach(content.rows) { item in
                    compareRow(item, scale: scale)
                }
            }

            if let special = content.special {
                specialCard(special)
            }
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(cornerRadius: Radius.xxl)
    }

    var goodCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ReviewReportTitle(title: "よかったこと")

            VStack(spacing: 0) {
                ForEach(goodItems) { item in
                    goodRow(item, isLast: item.id == goodItems.last?.id)
                }
            }
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(cornerRadius: Radius.xxl)
    }
}

private extension ReviewClosingView {
    func compareRow(
        _ item: ReviewClosing.CompareRow,
        scale: Int
    ) -> some View {
        let row = item.row
        let color = Self.color(of: row.tone)

        return VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                Text(item.name)
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(Self.toneText(row.tone))
                    .textFont(.caption2, weight: .bold)
                    .foregroundStyle(color)
                    .padding(.horizontal, Spacing.s)
                    .padding(.vertical, Spacing.xxs)
                    .background(color.opacity(.subtle), in: Capsule())
                    .fixedSize()

                Spacer(minLength: 8)

                Text(ReviewYen.text(row.amount))
                    .displayFont(.callout, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .monospacedDigit()
                    .fixedSize()
            }

            track(row, scale: scale, color: color)

            HStack {
                Text("平均 \(ReviewYen.text(row.average))")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .monospacedDigit()

                Spacer(minLength: 8)

                Text(ReviewYen.signed(row.difference))
                    .textFont(.caption, weight: .bold)
                    .foregroundStyle(color)
                    .monospacedDigit()
            }

            if let why = notes.whys[item.id] {
                whyButton(item, why: why)
            }
        }
        .padding(.vertical, Spacing.m)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.line)
                .frame(height: 1)
        }
    }

    func whyButton(
        _ item: ReviewClosing.CompareRow,
        why: ReviewCompare.Why
    ) -> some View {
        Button {
            onOpenWhy(item, why)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                Image(systemName: "sparkles")
                    .sansFont(.caption2, weight: .bold)
                    .foregroundStyle(Palette.gold)

                ReviewEmphasisText(
                    parts: ReviewEmphasisText.parts(of: why),
                    face: .text(.caption),
                    weight: nil,
                    numberFace: .display(.callout),
                    color: Palette.text
                )
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

                DisclosureMark(.strongLink)
                    .foregroundStyle(Palette.accent)
            }
            .padding(.horizontal, Spacing.m)
            .padding(.vertical, Spacing.s)
            .background(
                Palette.lit.opacity(.faint),
                in: .rect(cornerRadius: ReviewReportRadius.block)
            )
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.top, Spacing.xs)
    }

    func track(
        _ row: ReviewCompare.Row,
        scale: Int,
        color: Color
    ) -> some View {
        let amount = CGFloat(row.amount) / CGFloat(scale)
        let average = CGFloat(row.average) / CGFloat(scale)

        return GeometryReader { proxy in
            let width = proxy.size.width

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Palette.lit.opacity(.subtle))
                    .frame(height: 6)

                Capsule()
                    .fill(color)
                    .frame(width: width * amount, height: 6)

                RoundedRectangle(cornerRadius: 2)
                    .fill(Palette.card)
                    .strokeBorder(Palette.text, lineWidth: 2)
                    .frame(width: 10, height: 10)
                    .rotationEffect(.degrees(45))
                    .offset(x: width * average - 5)

                Circle()
                    .fill(color)
                    .stroke(Palette.card, lineWidth: 3)
                    .frame(width: 12, height: 12)
                    .offset(x: width * amount - 6)
            }
            .frame(height: 14)
        }
        .frame(height: 14)
    }

    func goodRow(
        _ item: GoodItem,
        isLast: Bool
    ) -> some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: item.systemImage)
                .sansFont(.footnote, weight: .bold)
                .foregroundStyle(Palette.accent)
                .frame(width: 36, height: 36)
                .background(
                    Palette.lit.opacity(.subtle),
                    in: .rect(cornerRadius: ReviewReportRadius.block)
                )

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(item.title)
                    .textFont(.subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(item.detail)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 8)

            Text(item.value)
                .displayFont(.callout, weight: .bold)
                .foregroundStyle(Palette.accent)
                .monospacedDigit()
                .fixedSize()
        }
        .padding(.top, Spacing.m)
        .padding(.bottom, isLast ? 0 : 12)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.line)
                .frame(height: 1)
        }
    }
}

private extension ReviewClosingView {
    static let goodLimit = 2

    var compareScale: Int {
        let largest = content.rows.map { max($0.row.amount, $0.row.average) }.max() ?? 0
        return max(largest * 5 / 4, 1)
    }

    static func color(of tone: ReviewCompare.Tone) -> Color {
        switch tone {
        case .more: Palette.increase
        case .less: Palette.accent
        case .usual: Palette.subtext
        }
    }

    static func toneText(_ tone: ReviewCompare.Tone) -> String {
        switch tone {
        case .more: "多め"
        case .less: "少なめ"
        case .usual: "いつもどおり"
        }
    }
}
