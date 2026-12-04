import SwiftUI

public extension View {
    func onKeyboardOverlap(perform action: @escaping (CGFloat) -> Void) -> some View {
        modifier(KeyboardOverlapReader(action: action))
    }
}

private struct KeyboardOverlapReader: ViewModifier {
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

private extension KeyboardOverlapReader {
    static var keyboardChange: Notification.Name {
        UIResponder.keyboardWillChangeFrameNotification
    }

    var overlap: CGFloat {
        guard let keyboardTop else {
            return 0
        }

        return max(0, frame.maxY - keyboardTop)
    }

    func follow(_ note: Notification) {
        let end = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect

        guard let end else {
            return
        }

        keyboardTop = end.minY
    }
}
