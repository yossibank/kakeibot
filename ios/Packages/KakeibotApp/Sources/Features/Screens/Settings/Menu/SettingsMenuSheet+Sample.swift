#if DEBUG
import DesignSystem
import FeatureModels
import SwiftUI

extension SettingsMenuSheet {
    var sampleSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            sectionTitle("開発")

            Button {
                sample.state.presented.prompt.show(.insert)
            } label: {
                row("テストデータを入れる", systemImage: "wand.and.stars")
            }
            .buttonStyle(.plain)
            .disabled(sample.state.task.isRunning)
            .padding(.horizontal, Spacing.l)
            .card()
            .confirmationDialog(
                "4 か月分の記録・予算・テンプレート・固定費を足します",
                isPresented: Bindable(sample.state).presented.prompt[.insert],
                titleVisibility: .visible
            ) {
                Button("足す") {
                    sample.perform { [today] in
                        await $0.insert(today: today)
                    }
                }
            }

            if sample.state.task.isRunning {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }

            if let message = sample.state.notices.progress?.message {
                Text(message)
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .padding(.leading, Spacing.s)
            }
        }
    }
}
#endif
