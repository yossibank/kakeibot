import DesignSystem
import SwiftUI

struct HomeCardLink: View {
    let action: () -> Void

    var body: some View {
        Button("すべて", action: action)
            .textFont(.caption)
            .foregroundStyle(Palette.accent)
            .frame(minHeight: 44)
    }
}
