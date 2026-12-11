import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct WhatsNewSheet: View {
    @Environment(\.dismiss) private var dismiss

    @State private var model: WhatsNewModel

    private let revealsSteps: Bool
    private let onTry: (WhatsNewRelease.Action) -> Void

    public init(
        seenVersion: String?,
        version: String = WhatsNewRelease.latestVersion,
        revealsSteps: Bool = true,
        onTry: @escaping (WhatsNewRelease.Action) -> Void
    ) {
        let model = WhatsNewModel(
            seenVersion: seenVersion,
            version: version,
            versions: WhatsNewRelease.all.map(\.version)
        )

        _model = State(initialValue: model)

        self.revealsSteps = revealsSteps
        self.onTry = onTry
    }

    public var body: some View {
        VStack(spacing: Spacing.l) {
            header

            versionPicker

            ScrollViewReader { proxy in
                ScrollView {
                    if let release {
                        section(release) { id in
                            withAnimation(.smooth) {
                                proxy.scrollTo(id, anchor: .top)
                            }
                        }
                        .padding(.vertical, Spacing.s)
                    }
                }
                .id(model.state.fields.version)
                .transition(.opacity)
                .scrollIndicators(.hidden)
                .contentMargins(.horizontal, 20, for: .scrollContent)
                .padding(.horizontal, -20)
            }
            .animation(.snappy, value: model.state.fields.version)
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .backdrop()
    }
}

private extension WhatsNewSheet {
    var header: some View {
        ZStack {
            SheetTitle("お知らせ")

            HStack {
                RingButton(systemImage: "xmark") {
                    dismiss()
                }

                Spacer()
            }
        }
    }

    var versionPicker: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Spacing.s) {
                ForEach(WhatsNewRelease.all) { release in
                    versionChip(release)
                }
            }
            .padding(.vertical, Spacing.xxs)
        }
        .haptic(.selection, trigger: model.state.fields.version)
        .scrollIndicators(.hidden)
        .contentMargins(.horizontal, 20, for: .scrollContent)
        .padding(.horizontal, -20)
    }

    func versionChip(_ release: WhatsNewRelease) -> some View {
        let isSelected = release.version == model.state.fields.version

        return Button {
            model.choose(release.version)
        } label: {
            HStack(spacing: Spacing.s) {
                Text(release.version)
                    .textFont(.subheadline, weight: isSelected ? .bold : .medium)
                    .monospacedDigit()

                if model.output.isNew(release.version) {
                    Circle()
                        .fill(isSelected ? Palette.backgroundTop : Palette.negative)
                        .frame(width: 8, height: 8)
                }
            }
            .foregroundStyle(isSelected ? Palette.backgroundTop : Palette.accentStrong)
            .padding(.horizontal, Spacing.l)
            .frame(height: 36)
            .background(
                isSelected ? AnyShapeStyle(Palette.accent) : AnyShapeStyle(Palette.card),
                in: .capsule
            )
            .overlay {
                Capsule()
                    .stroke(Palette.outline, lineWidth: isSelected ? 0 : 0.8)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }

    func section(
        _ release: WhatsNewRelease,
        onJump: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            summary(release, onJump: onJump)

            ForEach(release.features) { feature in
                WhatsNewCard(
                    feature: feature,
                    revealsSteps: revealsSteps,
                    onTry: onTry
                )
                .id(feature.id)
            }
        }
    }

    func summary(
        _ release: WhatsNewRelease,
        onJump: @escaping (String) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                Text("\(release.features.count) つの新しいこと")
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(Palette.text)

                Text(release.month)
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 0)
            }

            RowOrColumnLayout(rowSpacing: Spacing.s, columnSpacing: Spacing.s) {
                chips(release, onJump: onJump)
            }
        }
        .padding(Spacing.l)
        .background(Palette.lit.opacity(.subtle), in: .rect(cornerRadius: Radius.xl))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.xl)
                .stroke(Palette.outline, lineWidth: 1)
        }
    }

    func chips(
        _ release: WhatsNewRelease,
        onJump: @escaping (String) -> Void
    ) -> some View {
        ForEach(release.features) { feature in
            Button {
                onJump(feature.id)
            } label: {
                Label(feature.shortTitle, systemImage: feature.systemImage)
                    .textFont(.caption, weight: .semibold)
                    .foregroundStyle(Palette.accentStrong)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, Spacing.s)
                    .frame(height: 32)
                    .background(Palette.card, in: .capsule)
                    .overlay {
                        Capsule()
                            .stroke(Palette.outline, lineWidth: 0.8)
                    }
            }
            .buttonStyle(.plain)
        }
    }
}

private extension WhatsNewSheet {
    var release: WhatsNewRelease? {
        WhatsNewRelease.all.first { $0.version == model.output.version }
    }
}

#Preview {
    WhatsNewSheet(seenVersion: nil) { _ in }
}
