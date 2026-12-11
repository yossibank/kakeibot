import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct SettingsIconEditor<Field: Hashable>: View {
    @Environment(\.themeStyle.displayFont) private var themeFont
    @Environment(\.themeStyle.textSize.scale) private var textScale
    @Environment(\.themeStyle.corner) private var corner

    let model: SettingsIconEditorModel

    var focus: FocusState<Field?>.Binding

    let textField: Field

    var body: some View {
        VStack(spacing: Spacing.l) {
            colors

            CapsulePicker(
                selection: Bindable(model.state).fields.markKind,
                options: Self.markOptions
            )

            markChooser
        }
        .onChange(of: model.state.fields.markKind) {
            focus.wrappedValue = nil
        }
        .onChange(of: model.state.fields.glyph) {
            focus.wrappedValue = nil
        }
        .onChange(of: model.state.fields.emoji) {
            focus.wrappedValue = nil
        }
        .onChange(of: model.state.fields.color) {
            focus.wrappedValue = nil
        }
    }
}

private extension SettingsIconEditor {
    typealias MarkOption = CapsulePicker<SettingsIconEditorModel.MarkKind>.Option
}

private extension SettingsIconEditor {
    var colors: some View {
        LazyVGrid(columns: Self.colorColumns, spacing: Spacing.xs) {
            ForEach(SettingsIconEditorModel.colors, id: \.self) { hex in
                colorButton(hex)
            }

            ColorPicker(
                "ほかの色",
                selection: customColor,
                supportsOpacity: false
            )
            .labelsHidden()
            .frame(width: 30, height: 30)
        }
    }

    @ViewBuilder
    var markChooser: some View {
        switch model.state.fields.markKind {
        case .glyph:
            glyphChooser

        case .emoji:
            emojiChooser

        case .text:
            textChooser
        }
    }

    var glyphChooser: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            ForEach(SettingsIconEditorModel.glyphSections) { section in
                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionTitle(section.title)

                    LazyVGrid(columns: Self.gridColumns, spacing: Spacing.s) {
                        ForEach(section.glyphs, id: \.self) { glyph in
                            glyphButton(glyph)
                        }
                    }
                }
            }
        }
    }

    var emojiChooser: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            ForEach(SettingsIconEditorModel.emojiSections) { section in
                VStack(alignment: .leading, spacing: Spacing.s) {
                    SectionTitle(section.title)

                    LazyVGrid(columns: Self.gridColumns, spacing: Spacing.s) {
                        ForEach(section.emojis, id: \.self) { emoji in
                            emojiButton(emoji)
                        }
                    }
                }
            }
        }
    }

    var textChooser: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SettingsField(
                "3 文字まで",
                text: textBinding,
                font: .display(
                    .headline,
                    in: themeFont,
                    scale: textScale
                ),
                focus: focus,
                field: textField
            )

            SettingsNote("「外」「推し」のように、短い文字をアイコンにできます")
        }
    }

    func glyphButton(_ glyph: Icon.Glyph) -> some View {
        let isSelected = model.state.fields.glyph == glyph

        return Button {
            model.state.fields.glyph = glyph
        } label: {
            tile(isSelected: isSelected) {
                Image(systemName: glyph.symbolName)
                    .resizable()
                    .scaledToFit()
                    .fontWeight(.light)
                    .foregroundStyle(isSelected ? Palette.accent : Palette.subtext)
                    .frame(maxHeight: 20)
                    .padding(Spacing.xs)
            }
        }
        .buttonStyle(.plain)
    }

    func emojiButton(_ emoji: String) -> some View {
        let isSelected = model.state.fields.emoji == emoji

        return Button {
            model.inputEmoji(emoji)
        } label: {
            tile(isSelected: isSelected) {
                Text(emoji)
                    .textFont(.title3)
            }
        }
        .buttonStyle(.plain)
    }

    func tile(
        isSelected: Bool,
        @ViewBuilder mark: () -> some View
    ) -> some View {
        let stroke = isSelected ? markColor : Palette.line

        return RoundedRectangle(cornerRadius: corner.radius(Radius.m), style: .continuous)
            .strokeBorder(stroke, lineWidth: 1)
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                mark()
            }
            .contentShape(.rect)
    }

    func colorButton(_ hex: String) -> some View {
        let isSelected = model.state.fields.color == hex
        let fill = Color(hex: hex) ?? Palette.subtext
        let ring = isSelected ? fill : Color.clear

        return Button {
            model.state.fields.color = hex
        } label: {
            Circle()
                .fill(fill)
                .padding(Spacing.xs)
                .overlay {
                    Circle()
                        .strokeBorder(ring, lineWidth: 1.5)
                }
                .aspectRatio(1, contentMode: .fit)
                .frame(maxWidth: 30)
                .frame(maxWidth: .infinity)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension SettingsIconEditor {
    static var markOptions: [MarkOption] {
        [
            .init("絵柄", value: .glyph),
            .init("絵文字", value: .emoji),
            .init("文字", value: .text)
        ]
    }

    static var colorColumns: [GridItem] {
        let column = GridItem(.flexible(), spacing: Spacing.xxs)
        return Array(repeating: column, count: 11)
    }

    static var gridColumns: [GridItem] {
        let column = GridItem(.flexible(), spacing: Spacing.s)
        return Array(repeating: column, count: 8)
    }

    var customColor: Binding<Color> {
        Binding(
            get: {
                markColor
            },
            set: { color in
                model.state.fields.color = color.hex
            }
        )
    }

    var textBinding: Binding<String> {
        Binding(
            get: {
                model.state.fields.text
            },
            set: { value in
                model.inputText(value)
            }
        )
    }

    var markColor: Color {
        Color(hex: model.state.fields.color) ?? Palette.subtext
    }
}
