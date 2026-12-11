import DesignSystem
import SwiftUI

struct WhatsNewCard: View {
    @State private var layout: Layout

    let feature: WhatsNewRelease.Feature
    let onTry: (WhatsNewRelease.Action) -> Void

    init(
        feature: WhatsNewRelease.Feature,
        revealsSteps: Bool,
        onTry: @escaping (WhatsNewRelease.Action) -> Void
    ) {
        let shownSteps = revealsSteps ? 0 : feature.steps.count

        _layout = State(initialValue: Layout(shownSteps: Double(shownSteps)))

        self.feature = feature
        self.onTry = onTry
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            header

            steps

            details

            if let action = feature.action {
                CardButton(
                    feature.actionTitle,
                    style: .outlined(Palette.accent),
                    height: 40
                ) {
                    onTry(action)
                }
            }
        }
        .padding(Spacing.l)
        .card()
        .task {
            await revealSteps()
        }
    }
}

private extension WhatsNewCard {
    struct Layout {
        var shownSteps: Double
        var stepsWidth: CGFloat = 0
    }

    struct StepReveal: ViewModifier {
        let isShown: Bool

        func body(content: Content) -> some View {
            content
                .opacity(isShown ? 1 : 0)
                .offset(y: isShown ? 0 : 10)
                .scaleEffect(isShown ? 1 : 0.94)
        }
    }
}

private extension WhatsNewCard {
    var header: some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: feature.systemImage)
                .sansFont(.footnote, weight: .medium)
                .foregroundStyle(Palette.accent)
                .frame(width: 38, height: 38)
                .background(Palette.lit.opacity(.subtle), in: Circle())

            Text(feature.title)
                .displayFont(.callout, weight: .semibold)
                .foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    var steps: some View {
        Group {
            if layout.stepsWidth >= wideStepsWidth {
                wideSteps
            } else {
                listSteps
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            layout.stepsWidth = width
        }
    }

    var wideSteps: some View {
        VStack(spacing: Spacing.s) {
            HStack(spacing: Self.gap) {
                ForEach(indexedSteps, id: \.offset) { index, step in
                    if index > 0 {
                        chevron(index)
                    }

                    WhatsNewScene(kind: step.scene)
                        .frame(
                            minWidth: Self.minSceneWidth,
                            idealWidth: Self.minSceneWidth,
                            maxWidth: .infinity
                        )
                        .modifier(StepReveal(isShown: isShown(index)))
                }
            }

            HStack(alignment: .top, spacing: Self.gap) {
                ForEach(indexedSteps, id: \.offset) { index, step in
                    if index > 0 {
                        Color.clear
                            .frame(width: Self.chevronWidth, height: 1)
                    }

                    caption(step, number: index + 1)
                        .frame(
                            minWidth: Self.minSceneWidth,
                            idealWidth: Self.minSceneWidth,
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                        .modifier(StepReveal(isShown: isShown(index)))
                }
            }
        }
    }

    var listSteps: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            ForEach(indexedSteps, id: \.offset) { index, step in
                HStack(spacing: Spacing.m) {
                    WhatsNewScene(kind: step.scene)
                        .frame(width: Self.listSceneWidth)

                    caption(step, number: index + 1)

                    Spacer(minLength: 0)
                }
                .modifier(StepReveal(isShown: isShown(index)))
            }
        }
    }

    var details: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text(feature.lead)
                .textFont(.subheadline, weight: .semibold)
                .foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(feature.points, id: \.self) { point in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Palette.accent)

                    Text(point)
                        .foregroundStyle(Palette.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .textFont(.footnote)
            }

            if let note = feature.note {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(Palette.accent)

                    Text(note)
                        .foregroundStyle(Palette.subtext)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .textFont(.caption)
                .padding(.top, Spacing.xs)
            }
        }
    }

    func chevron(_ index: Int) -> some View {
        Image(systemName: "chevron.right")
            .textFont(.caption2, weight: .bold)
            .foregroundStyle(Palette.hint)
            .frame(width: Self.chevronWidth)
            .opacity(isShown(index) ? 1 : 0)
    }

    func caption(
        _ step: WhatsNewRelease.Step,
        number: Int
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            Text("\(number)")
                .textFont(.caption2, weight: .bold)
                .monospacedDigit()
                .foregroundStyle(Palette.backgroundTop)
                .frame(width: 16, height: 16)
                .background(Palette.accent, in: Circle())

            Text(step.caption)
                .textFont(.caption2, weight: .medium)
                .foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private extension WhatsNewCard {
    static let minSceneWidth: CGFloat = 88
    static let listSceneWidth: CGFloat = 116
    static let chevronWidth: CGFloat = 8
    static let gap: CGFloat = 4
    static let stepDelay: Duration = .milliseconds(320)

    var indexedSteps: [(offset: Int, element: WhatsNewRelease.Step)] {
        Array(feature.steps.enumerated())
    }

    var wideStepsWidth: CGFloat {
        let count = CGFloat(feature.steps.count)
        let joint = Self.chevronWidth + Self.gap * 2
        return Self.minSceneWidth * count + joint * max(count - 1, 0)
    }

    func isShown(_ index: Int) -> Bool {
        Double(index) < layout.shownSteps
    }

    func revealSteps() async {
        let shownSteps = Int(layout.shownSteps)

        guard shownSteps < feature.steps.count else {
            return
        }

        for count in (shownSteps + 1)...feature.steps.count {
            do {
                try await Task.sleep(for: Self.stepDelay)
            } catch {
                return
            }

            withAnimation(.spring(duration: 0.45, bounce: 0.25)) {
                layout.shownSteps = Double(count)
            }
        }
    }
}
