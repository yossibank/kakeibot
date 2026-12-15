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
        VStack(spacing: Spacing.l) {
            ScrollView {
                VStack(alignment: .leading, spacing: SettingsSpacing.section) {
                    Text("いただいた声は、これからの改善に使います。")
                        .textFont(.footnote)
                        .foregroundStyle(Palette.subtext)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)

                    topicSection

                    if let topic = model.state.fields.topic {
                        textSection(topic)

                        replyCard
                    } else {
                        SettingsEmptyNote(systemImage: "hand.tap", text: "上から選ぶと、書く欄が出ます")
                    }
                }
                .padding(.vertical, Spacing.s)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)

            PrimaryButton(model.state.task.isRunning ? "送信中…" : "送る") {
                send()
            }
            .disabled(!model.output.canSend)
        }
    }

    var topicSection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ContactStepTitle(1, "どんなお話ですか")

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
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("お返事がほしい")
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.text)

                    Text("オンにすると、メールを入れる欄が出ます")
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                }
            }
            .tint(Palette.accent)

            if model.state.fields.wantsReply {
                ContactEmailField(
                    text: Bindable(model.state).fields.email,
                    prompt: "お返事先のメールアドレス",
                    isInvalid: model.output.isEmailInvalid,
                    focus: $isEmailFocused
                )
            }
        }
    }

    func textSection(_ topic: FeedbackTopic) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ContactStepTitle(2, "書いてください")

            ScrollView(.horizontal) {
                HStack(spacing: Spacing.s) {
                    ForEach(FeedbackArea.allCases, id: \.self) { area in
                        ChipButton(
                            area.title,
                            isSelected: model.state.fields.areas.contains(area)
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

    func send() {
        isTextFocused = false
        isEmailFocused = false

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
