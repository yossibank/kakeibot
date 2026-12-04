import SwiftUI

public extension View {
    func floatingInput(
        isPresented: Bool,
        onDismiss: @escaping () -> Void,
        @ViewBuilder card: () -> some View
    ) -> some View {
        modifier(
            FloatingInputLayer(
                isPresented: isPresented,
                onDismiss: onDismiss,
                card: card()
            )
        )
    }
}

private struct FloatingInputLayer<Card: View>: ViewModifier {
    @State private var lift: CGFloat = 0

    let isPresented: Bool
    let onDismiss: () -> Void
    let card: Card

    func body(content: Content) -> some View {
        ZStack {
            content

            if isPresented {
                Scrim(.drawer)
                    .ignoresSafeArea()
                    .onTapGesture(perform: onDismiss)
                    .transition(.opacity)
                    .zIndex(1)

                card
                    .padding(.horizontal, Self.inset)
                    .padding(.bottom, Self.inset + lift)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .transition(Self.transition)
                    .zIndex(1)
            }
        }
        .onKeyboardOverlap { overlap in
            withAnimation(Self.keyboardMotion) {
                lift = overlap
            }
        }
        .ignoresSafeArea(.keyboard)
    }
}

private extension FloatingInputLayer {
    static var inset: CGFloat {
        12
    }

    static var transition: AnyTransition {
        .asymmetric(
            insertion: .opacity,
            removal: .scale(scale: 0.92, anchor: .bottom).combined(with: .opacity)
        )
    }

    static var keyboardMotion: Animation {
        .interpolatingSpring(mass: 3, stiffness: 1000, damping: 500)
    }
}
