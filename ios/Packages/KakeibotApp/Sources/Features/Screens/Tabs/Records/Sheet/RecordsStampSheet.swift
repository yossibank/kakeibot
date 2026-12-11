import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsStampSheet: View {
    @Binding var isAdding: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeStyle.corner) private var corner

    let date: LocalDate
    let choices: [Icon]
    let current: Icon?
    let editModel: () -> StampEditModel
    let onPick: (Icon) -> Void
    let onRemove: () -> Void

    var body: some View {
        FittedSheet {
            VStack(spacing: Spacing.xl) {
                header

                if choices.isEmpty {
                    RecordsSheetPlaceholder(
                        systemImage: "seal",
                        title: "スタンプがまだありません",
                        message: "スタンプを作ると、ここから押せます",
                        actionTitle: "スタンプを追加"
                    ) {
                        isAdding = true
                    }
                } else {
                    LazyVGrid(columns: Self.columns, spacing: Spacing.m) {
                        ForEach(choices, id: \.id) { icon in
                            choice(icon)
                        }
                    }
                    .padding(.vertical, Spacing.xs)
                }

                if current != nil {
                    Button {
                        onRemove()
                        dismiss()
                    } label: {
                        Label("スタンプを外す", systemImage: "xmark.circle")
                            .textFont(.subheadline)
                            .foregroundStyle(Palette.negative)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            StampEditSheet(model: editModel())
        }
    }
}

private extension RecordsStampSheet {
    var header: some View {
        SheetHeader("\(date.monthDayText) のスタンプ") {
            dismiss()
        } trailing: {
            if choices.isEmpty {
                SheetHeaderSlot()
            } else {
                RingButton(systemImage: "plus") {
                    isAdding = true
                }
            }
        }
    }

    func choice(_ icon: Icon) -> some View {
        let isCurrent = current?.id == icon.id
        let ring = isCurrent ? Palette.accent : Color.clear

        return Button {
            onPick(icon)
            dismiss()
        } label: {
            IconBadge(icon, size: 52)
                .padding(Spacing.xs)
                .overlay {
                    RoundedRectangle(cornerRadius: corner.radius(Radius.xl))
                        .stroke(ring, lineWidth: 1.5)
                }
                .frame(maxWidth: .infinity)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension RecordsStampSheet {
    static let columns = Array(
        repeating: GridItem(
            .flexible(),
            spacing: Spacing.m
        ),
        count: 5
    )
}
