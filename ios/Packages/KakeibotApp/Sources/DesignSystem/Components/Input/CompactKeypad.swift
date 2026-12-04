import Core
import SwiftUI

public struct CompactKeypad: View {
    @State private var pressCount = 0
    @State private var clearCount = 0
    @State private var submitCount = 0

    @Environment(\.themeStyle.corner) private var corner

    let accessories: [Keypad.Accessory]
    let keyHeight: CGFloat
    let submit: Submit?
    let onKey: (AmountCalculator.Key) -> Void

    public init(
        accessories: [Keypad.Accessory],
        keyHeight: CGFloat = CompactKeypad.minKeyHeight,
        submit: Submit? = nil,
        onKey: @escaping (AmountCalculator.Key) -> Void
    ) {
        self.accessories = accessories
        self.keyHeight = max(Self.minKeyHeight, keyHeight)
        self.submit = submit
        self.onKey = onKey
    }

    public var body: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 0) {
            GridRow {
                ForEach(0...Self.digitColumns, id: \.self) { _ in
                    Color.clear
                        .frame(height: 0)
                }
            }

            GridRow {
                digitGrid
                    .gridCellColumns(Self.digitColumns)

                trailingColumn
            }
        }
        .haptic(.impact(weight: .light), trigger: pressCount)
        .haptic(.impact(weight: .medium), trigger: clearCount)
        .haptic(.success, trigger: submitCount)
        .background {
            KeyCatcher { characters in
                guard let key = Keypad.key(typed: characters), Self.accepts(key) else {
                    return false
                }

                press(key)

                return true
            }
        }
    }
}

public extension CompactKeypad {
    struct Submit {
        let title: String
        let isEnabled: Bool
        let action: () -> Void

        public init(
            _ title: String,
            isEnabled: Bool,
            action: @escaping () -> Void
        ) {
            self.title = title
            self.isEnabled = isEnabled
            self.action = action
        }
    }
}

public extension CompactKeypad {
    static let minKeyHeight: CGFloat = 48
    static let rowSpacing: CGFloat = 8

    static var minHeight: CGFloat {
        height(keyHeight: minKeyHeight)
    }

    static func height(keyHeight: CGFloat) -> CGFloat {
        let count = CGFloat(rows.count)
        return keyHeight * count + rowSpacing * (count - 1)
    }

    static func keyHeight(filling height: CGFloat) -> CGFloat {
        let count = CGFloat(rows.count)
        return max(minKeyHeight, (height - rowSpacing * (count - 1)) / count)
    }
}

private extension CompactKeypad {
    var deleteButton: some View {
        Button {
            press(.delete)
        } label: {
            Image(systemName: "delete.left")
                .sansFont(.headline, weight: .light)
                .foregroundStyle(Palette.text)
                .frame(maxWidth: .infinity, minHeight: sideKeyHeight)
                .background(Palette.faint, in: shape)
                .overlay {
                    shape
                        .strokeBorder(Palette.hairline, lineWidth: 1)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: Self.clearPressDuration)
                .onEnded { _ in
                    clearCount += 1
                    onKey(.clear)
                }
        )
    }

    var digitGrid: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: Self.rowSpacing) {
            ForEach(Array(Self.rows.enumerated()), id: \.offset) { _, keys in
                GridRow {
                    ForEach(keys, id: \.self) { key in
                        digitButton(key)
                    }
                }
            }
        }
    }

    var trailingColumn: some View {
        VStack(spacing: Self.rowSpacing) {
            deleteButton

            ForEach(Array(shownAccessories.enumerated()), id: \.offset) { _, accessory in
                accessoryButton(accessory)
            }

            if let submit {
                submitButton(submit)
            }
        }
    }

    func submitButton(_ submit: Submit) -> some View {
        Button {
            submitCount += 1
            submit.action()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.up")
                    .sansFont(.small, weight: .bold)

                Text(submit.title)
                    .textFont(.body, weight: .bold)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(submit.isEnabled ? Palette.backgroundBottom : Palette.hint)
            .frame(maxWidth: .infinity, minHeight: submitHeight)
            .background {
                submitFace(isEnabled: submit.isEnabled)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .disabled(!submit.isEnabled)
    }

    @ViewBuilder
    func submitFace(isEnabled: Bool) -> some View {
        if isEnabled {
            shape
                .fill(Palette.gold)
                .glow(Palette.glow, radius: 10, y: 2)
        } else {
            shape
                .strokeBorder(Palette.line, style: .dashed)
        }
    }

    func digitButton(_ key: AmountCalculator.Key) -> some View {
        Button {
            press(key)
        } label: {
            Text(Self.title(of: key))
                .displayFont(style: .title2)
                .foregroundStyle(Palette.text)
                .frame(maxWidth: .infinity, minHeight: keyHeight)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    func accessoryButton(_ accessory: Keypad.Accessory) -> some View {
        Button {
            pressCount += 1
            accessory.action()
        } label: {
            Text(accessory.title)
                .textFont(.subheadline, weight: .semibold)
                .foregroundStyle(accessory.isActive ? Palette.accentStrong : Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: sideKeyHeight)
                .background(
                    accessory.isActive ? Palette.lit.opacity(.soft) : Palette.faint,
                    in: shape
                )
                .overlay {
                    shape
                        .strokeBorder(
                            accessory.isActive ? Palette.accent : Palette.hairline,
                            lineWidth: 1
                        )
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension CompactKeypad {
    static let clearPressDuration = 0.5
    static let digitColumns = 3

    static let rows: [[AmountCalculator.Key]] = [
        [.digit(1), .digit(2), .digit(3)],
        [.digit(4), .digit(5), .digit(6)],
        [.digit(7), .digit(8), .digit(9)],
        [.doubleZero, .digit(0), .tripleZero]
    ]

    var shownAccessories: [Keypad.Accessory] {
        Array(accessories.prefix(Self.rows.count - 2))
    }

    var sideKeyHeight: CGFloat {
        guard submit == nil else {
            return keyHeight
        }

        let keys = CGFloat(shownAccessories.count + 1)

        return (Self.height(keyHeight: keyHeight) - Self.rowSpacing * (keys - 1)) / keys
    }

    var submitHeight: CGFloat {
        let span = CGFloat(Self.rows.count - 1 - shownAccessories.count)
        return keyHeight * span + Self.rowSpacing * (span - 1)
    }

    var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(12))
    }

    static func accepts(_ key: AmountCalculator.Key) -> Bool {
        switch key {
        case .digit, .delete: true
        default: false
        }
    }

    static func title(of key: AmountCalculator.Key) -> String {
        switch key {
        case let .digit(value): String(value)
        case .doubleZero: "00"
        case .tripleZero: "000"
        default: ""
        }
    }

    func press(_ key: AmountCalculator.Key) {
        pressCount += 1
        onKey(key)
    }
}

#Preview {
    CompactKeypad(
        accessories: [
            Keypad.Accessory("値引") {},
            Keypad.Accessory("税込") {}
        ],
        submit: CompactKeypad.Submit("追加", isEnabled: true) {}
    ) { _ in }
        .padding()
        .background(Palette.background)
}
