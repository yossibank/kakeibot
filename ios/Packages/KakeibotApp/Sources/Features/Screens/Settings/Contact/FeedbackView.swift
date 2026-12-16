import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct FeedbackView: View {
    @State private var model: FeedbackModel

    @FocusState private var isTextFocused: Bool
    @FocusState private var isEmailFocused: Bool

    @Environment(\.dismiss) private var dismiss

    public init(model: FeedbackModel) {
        _model = State(initialValue: model)
    }

    public var body: some View {
        VStack(spacing: SettingsSpacing.header) {
            SettingsBackHeader("ご意見・機能要望") {
                close()
            }

            if model.state.outcome.value == nil {
                form
            } else {
                ContactSentView(title: "受け取りました", note: model.output.sentNote) {
                    dismiss()
                }
                .transition(.opacity)
            }
        }
        .settingsScreen(errorNotice: model.state.notices.error)
        .confirmsDiscard(
            when: model.output.isChanged,
            isPresented: Bindable(model.state).presented.prompt[.discard]
        ) {
            dismiss()
        }
        .animation(.snappy, value: model.state.fields.topic)
        .animation(.snappy, value: model.state.fields.wantsReply)
        .animation(.snappy, value: model.state.outcome)
    }
}

private extension FeedbackView {
    var form: some View {
        ContactForm(
            isRunning: model.state.task.isRunning,
            canSend: model.output.canSend,
            hint: model.output.sendHint,
            isEditing: isTextFocused || isEmailFocused,
            onEndEditing: endEditing,
            onSend: send
        ) {
            ContactIntroCard(
                systemImage: "text.bubble",
                title: "ご意見をお聞かせください",
                note: "いただいたご意見は、今後の改善に役立てます。"
            )

            ContactProgressBar(done: model.output.progress, total: 3)
                .padding(.horizontal, Spacing.xxs)

            topicSection

            if let topic = model.state.fields.topic {
                textSection(topic)

                replyCard
            } else {
                SettingsEmptyNote(systemImage: "hand.tap", text: "上から選ぶと、入力欄が表示されます")
            }
        }
    }

    var topicSection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ContactStepTitle(1, "どんな内容ですか")

            LazyVGrid(
                columns: [GridItem(spacing: Spacing.m), GridItem(spacing: Spacing.m)],
                spacing: Spacing.m
            ) {
                ForEach(FeedbackTopic.allCases, id: \.self) { topic in
                    FeedbackTopicTile(topic: topic, isSelected: model.state.fields.topic == topic) {
                        model.choose(topic)
                    }
                }
            }
        }
    }

    var replyCard: some View {
        SettingsFormCard(spacing: Spacing.m) {
            Toggle(isOn: Bindable(model.state).fields.wantsReply) {
                HStack(spacing: Spacing.m) {
                    Image(systemName: "envelope")
                        .sansFont(.footnote)
                        .foregroundStyle(Palette.accent)
                        .frame(width: 32, height: 32)
                        .background(Palette.cardTint, in: .circle)

                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text("返信を希望する")
                            .textFont(.subheadline)
                            .foregroundStyle(Palette.text)

                        Text("オンにすると、返信先を入力できます")
                            .textFont(.caption)
                            .foregroundStyle(Palette.subtext)
                    }
                }
            }
            .tint(Palette.accent)

            if model.state.fields.wantsReply {
                ContactEmailField(
                    text: Bindable(model.state).fields.email,
                    prompt: "返信先のメールアドレス",
                    isInvalid: model.output.isEmailInvalid,
                    focus: $isEmailFocused
                )
            }
        }
    }

    func textSection(_ topic: FeedbackTopic) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ContactStepTitle(2, "内容を書いてください", note: "どの画面か（いくつでも）")

            ScrollView(.horizontal) {
                HStack(spacing: Spacing.s) {
                    ForEach(FeedbackArea.allCases, id: \.self) { area in
                        let isSelected = model.state.fields.areas.contains(area)

                        ChipButton(
                            area.title,
                            systemImage: isSelected ? "checkmark" : nil,
                            isSelected: isSelected
                        ) {
                            model.toggle(area)
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)

            ContactTextCard(
                text: Bindable(model.state).fields.text,
                placeholder: topic.placeholder,
                height: 120,
                isOverLimit: model.output.isOverLimit,
                focus: $isTextFocused
            ) {
                ScrollView(.horizontal) {
                    HStack(spacing: Spacing.xs) {
                        ForEach(topic.starters, id: \.self) { starter in
                            ChipButton("〜" + starter, systemImage: "plus", outline: .dashed) {
                                model.insert(starter)
                                isTextFocused = true
                            }
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}

private extension FeedbackView {
    func close() {
        if model.output.isChanged {
            model.state.presented.prompt.show(.discard)
        } else {
            dismiss()
        }
    }

    func endEditing() {
        isTextFocused = false
        isEmailFocused = false
    }

    func send() {
        endEditing()

        model.perform {
            await $0.send()
        }
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        NavigationStack {
            FeedbackView(model: FeedbackModel(parts: parts, sender: ContactSender { _ in }))
        }
    }
}
