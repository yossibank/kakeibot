import SwiftUI

public extension View {
    func onKeyboardOverlap(perform action: @escaping (CGFloat) -> Void) -> some View {
        modifier(KeyboardOverlapReader(action: action))
    }
}

struct KeyboardOverlapReader: ViewModifier {
    @State private var frame: CGRect = .zero
    @State private var keyboardTop: CGFloat?

    let action: (CGFloat) -> Void

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { frame in
                self.frame = frame
            }
            .onReceive(NotificationCenter.default.publisher(for: Self.keyboardChange)) { note in
                follow(note)
            }
            .onChange(of: overlap) { _, overlap in
                action(overlap)
            }
    }
}

extension KeyboardOverlapReader {
    nonisolated static func overlap(
        for frame: CGRect,
        keyboardTop: CGFloat
    ) -> CGFloat {
        max(0, frame.maxY - keyboardTop)
    }
}

private extension KeyboardOverlapReader {
    static var keyboardChange: Notification.Name {
        UIResponder.keyboardWillChangeFrameNotification
    }

    var overlap: CGFloat {
        keyboardTop.map { Self.overlap(for: frame, keyboardTop: $0) } ?? 0
    }

    func follow(_ note: Notification) {
        let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect

        guard let end else {
            return
        }

        keyboardTop = end.minY
    }
}
