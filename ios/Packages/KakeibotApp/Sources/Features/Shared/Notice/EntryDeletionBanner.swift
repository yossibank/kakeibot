import DesignSystem
import FeatureModels
import SwiftUI

struct EntryDeletionBanner: View {
    @State private var layout = Layout()

    let change: EntryChange
    let seconds: Int
    let onUndo: () -> Void

    var body: some View {
        HStack(spacing: Spacing.m) {
            NoticeBadge(systemImage: "trash", tone: .error)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.xs) {
                    subject

                    amountAndPredicate
                }

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    subject

                    amountAndPredicate
                }

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    subject

                    amount

                    predicate
                }
            }
            .textFont(.footnote)
            .foregroundStyle(Palette.text)
            .layoutPriority(1)

            Spacer(minLength: 8)

            undoButton
        }
        .padding(.leading, Spacing.m)
        .padding(.trailing, Spacing.s)
        .padding(.vertical, Spacing.s)
        .frame(minHeight: 54)
        .overlay(alignment: .bottom) {
            timeLine
        }
        .noticeCapsule(.error)
        .shadow(color: Palette.shadow.opacity(.medium), radius: 20, y: 10)
        .onAppear {
            withAnimation(.linear(duration: Double(seconds))) {
                layout.remaining = 0
            }
        }
    }
}

private extension EntryDeletionBanner {
    struct Layout {
        var remaining: Double = 1
    }
}

private extension EntryDeletionBanner {
    var subject: some View {
        Text(change.subject)
            .lineLimit(1)
            .truncationMode(.tail)
    }

    var amount: some View {
        Text(change.amountText)
            .monospacedDigit()
            .fixedSize()
    }

    var predicate: some View {
        Text(change.predicate)
            .fixedSize()
    }

    var amountAndPredicate: some View {
        HStack(spacing: Spacing.xs) {
            amount

            predicate
        }
    }

    var undoButton: some View {
        Button(action: onUndo) {
            Text("取り消す")
                .textFont(.caption, weight: .semibold)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Spacing.l)
                .frame(height: 34)
                .goldBackground()
        }
        .buttonStyle(.plain)
    }

    var timeLine: some View {
        Capsule()
            .fill(Palette.negative.opacity(.strong))
            .frame(height: 2)
            .scaleEffect(x: layout.remaining, anchor: .leading)
            .padding(.horizontal, 28)
            .padding(.bottom, Spacing.xs)
    }
}
