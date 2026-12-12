import Core
import FeatureModels
import SwiftUI

public struct TemplateListView: View {
    private let parts: ScreenParts
    private let type: Entry.Kind

    public init(
        parts: ScreenParts,
        type: Entry.Kind = .expense
    ) {
        self.parts = parts
        self.type = type
    }

    public var body: some View {
        SettingsBoardPage(TemplateBoard(parts: parts, type: type))
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        NavigationStack {
            TemplateListView(parts: parts)
        }
    }
}
