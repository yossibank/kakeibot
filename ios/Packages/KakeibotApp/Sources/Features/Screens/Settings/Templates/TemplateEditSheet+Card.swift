import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension TemplateEditSheet {
    var amountValue: String {
        model.output.amount.map { Yen.text($0) } ?? "毎回入れる"
    }

    var preview: some View {
        VStack(spacing: Spacing.l) {
            card

            SettingsPreviewNote("ホームでは、このカードで並びます")
        }
        .padding(.vertical, Spacing.m)
        .frame(maxWidth: .infinity)
        .background {
            EllipticalGradient(
                colors: [Palette.lit.opacity(.soft), .clear],
                center: .center,
                startRadiusFraction: 0,
                endRadiusFraction: 0.5
            )
        }
    }

    var capsulePreview: some View {
        VStack(spacing: Spacing.s) {
            HStack(spacing: Spacing.s) {
                IconImage(categoryIcon, size: 12)
                    .foregroundStyle(Palette.accent)

                Text(previewName)
                    .foregroundStyle(Palette.text)
                    .truncationMode(.tail)

                Text(amountValue)
                    .displayFont(.caption)
                    .foregroundStyle(Palette.accentStrong)
                    .layoutPriority(1)
            }
            .textFont(size: .caption)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.leading, Spacing.s)
            .padding(.trailing, Spacing.m)
            .frame(height: 30)
            .overlay {
                Capsule()
                    .stroke(Palette.accent.opacity(.muted), lineWidth: 1)
            }

            SettingsPreviewNote("入力シートでは、この形で並びます")
        }
        .frame(maxWidth: .infinity)
    }

    var memoCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack {
                Label("メモ", systemImage: "square.and.pencil")
                    .textFont(.caption)
                    .foregroundStyle(Palette.accent)

                Spacer()

                RingButton(systemImage: "checkmark", style: .prominent) {
                    closePanel()
                }
            }

            TextField(
                "メモ",
                text: Bindable(model.state).fields.memo,
                prompt: Text("メモを書く").foregroundStyle(Palette.hint),
                axis: .vertical
            )
            .lineLimit(1...4)
            .textFont(.subheadline)
            .foregroundStyle(Palette.text)
            .tint(Palette.accent)
            .focused($focus, equals: .memo)
        }
        .padding(Spacing.l)
        .floatingCard()
        .task {
            focus = .memo
        }
    }
}

private extension TemplateEditSheet {
    var card: some View {
        TemplateCard(icon: categoryIcon, detail: detail, size: .large) {
            HStack(spacing: Spacing.s) {
                TextField(
                    "名前",
                    text: Bindable(model.state).fields.name,
                    prompt: Text("名前を入れる").foregroundStyle(Palette.hint)
                )
                .font(TemplateCardSize.large.nameFont(in: themeStyle))
                .foregroundStyle(Palette.accentStrong)
                .tint(Palette.accent)
                .submitLabel(.done)
                .focused($focus, equals: .name)
                .onSubmit {
                    focus = nil
                }

                Button {
                    focus = .name
                } label: {
                    EditBadge(size: 16)
                        .frame(width: 32, height: 32)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .opacity(nameBadgeOpacity)
            }
            .padding(.bottom, Spacing.s)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(nameLine)
                    .frame(height: 1)
            }
        } amount: {
            Button {
                open(.amount)
            } label: {
                HStack(spacing: Spacing.s) {
                    TemplateCardAmount(amount: model.output.amount, size: .large)

                    Spacer(minLength: 8)

                    EditBadge(size: 16)
                        .frame(width: 32, height: 32)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
        .glow(Palette.glow.opacity(.subtle), radius: 30)
        .background(alignment: .bottom) {
            Ellipse()
                .fill(Palette.softShadow.opacity(.medium))
                .frame(width: 260, height: 22)
                .blur(radius: 14)
                .offset(y: 26)
        }
    }
}

private extension TemplateEditSheet {
    var categoryIcon: Icon? {
        model.output.selectedCategory.flatMap { model.output.icon(for: $0) }
    }

    var detail: String {
        let parts = [
            model.output.selectedCategory?.name,
            model.output.selectedTag?.name,
            model.output.selectedWallet?.name
        ]

        return parts.rowDetail ?? ""
    }

    var nameBadgeOpacity: Double {
        focus == .name ? 0 : 1
    }

    var nameLine: Color {
        if model.state.notices.error.message != nil,
           model.state.fields.name.isEmpty {
            Palette.negative
        } else if focus == .name {
            Palette.accent
        } else {
            Palette.accent.opacity(.medium)
        }
    }

    var previewName: String {
        model.state.fields.name.isEmpty ? "名前" : model.state.fields.name
    }
}
