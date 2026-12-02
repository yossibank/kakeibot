import SwiftUI

public extension View {
    func edgeFade(
        _ length: CGFloat = 20,
        edges: VerticalEdge.Set = .all
    ) -> some View {
        mask {
            VStack(spacing: 0) {
                if edges.contains(.top) {
                    LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                        .frame(height: length)
                }

                Color.black

                if edges.contains(.bottom) {
                    LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                        .frame(height: length)
                }
            }
        }
    }

    func sideFade(
        _ length: CGFloat = 20,
        edges: HorizontalEdge.Set = .all
    ) -> some View {
        mask {
            HStack(spacing: 0) {
                if edges.contains(.leading) {
                    LinearGradient(
                        colors: [.clear, .black],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: length)
                }

                Color.black

                if edges.contains(.trailing) {
                    LinearGradient(
                        colors: [.black, .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: length)
                }
            }
        }
    }
}
