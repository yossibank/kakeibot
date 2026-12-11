import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct SettingsIntroCard: View {
    private let systemImage: String
    private let headline: (String, String)
    private let notes: [Note]
    private let hint: SettingsFold?

    init(
        systemImage: String,
        headline: (String, String),
        notes: [Note] = [],
        hint: SettingsFold? = nil
    ) {
        self.systemImage = systemImage
        self.headline = headline
        self.notes = notes
        self.hint = hint
    }

    var body: some View {
        if let hint {
            VStack(spacing: 0) {
                if hint.input.isClosed == false {
                    card
                        .transition(Self.transition)
                }
            }
            .task {
                await hint.load()
            }
        } else {
            card
        }
    }
}

extension SettingsIntroCard {
    struct Note {
        let systemImage: String
        let text: String

        init(
            _ systemImage: String,
            _ text: String
        ) {
            self.systemImage = systemImage
            self.text = text
        }
    }
}

private extension SettingsIntroCard {
    var card: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            HStack(spacing: Spacing.m) {
                Image(systemName: systemImage)
                    .sansFont(.callout, weight: .light)
                    .foregroundStyle(Palette.accent)
                    .frame(width: 40, height: 40)
                    .overlay {
                        Circle()
                            .stroke(Palette.outline, lineWidth: 0.8)
                    }

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(headline.0)
                    Text(headline.1)
                }
                .displayFont(.callout, weight: .medium)
                .foregroundStyle(Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)

                if let hint {
                    RingButton(
                        systemImage: "xmark",
                        size: .small
                    ) {
                        withAnimation(.snappy) {
                            hint.setClosed(true)
                        }
                    }
                }
            }

            if !notes.isEmpty {
                Hairline()

                VStack(alignment: .leading, spacing: Spacing.m) {
                    ForEach(notes) { note in
                        row(note)
                    }
                }
            }
        }
        .padding(Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    func row(_ note: Note) -> some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: note.systemImage)
                .sansFont(.caption2, weight: .medium)
                .foregroundStyle(Palette.accent)
                .frame(width: 22)

            Text(note.text)
                .textFont(.footnote)
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }
}

private extension SettingsIntroCard {
    static var transition: AnyTransition {
        .opacity.combined(with: .scale(scale: 0.96, anchor: .top))
    }
}

extension SettingsIntroCard.Note {
    static let arrange = Self("hand.draw", "長押しで並べ替え・非表示にできます")
    static let swipeDelete = Self("hand.point.left", "横に払うと、非表示と削除を選べます")
}

extension SettingsIntroCard.Note: Identifiable {
    var id: String {
        systemImage + text
    }
}

#Preview {
    SettingsIntroCard(
        systemImage: "building.columns",
        headline: ("お金を置く所ごとに", "残高を分けて数えます"),
        notes: [.arrange, .swipeDelete]
    )
    .padding()
    .background(Palette.background)
}
