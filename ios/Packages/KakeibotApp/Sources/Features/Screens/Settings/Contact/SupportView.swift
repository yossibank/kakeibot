import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct SupportView: View {
    @State private var model: SupportModel

    @FocusState private var isTextFocused: Bool
    @FocusState private var isEmailFocused: Bool

    @Environment(\.dismiss) private var dismiss

    public init(model: SupportModel) {
        _model = State(initialValue: model)
    }

    public var body: some View {
        VStack(spacing: SettingsSpacing.header) {
            SettingsBackHeader("ご質問・不具合") {
                close()
            }

            if model.state.outcome.value == nil {
                form
            } else {
                ContactSentView(title: "送信しました", note: model.output.sentNote) {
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
        .animation(.snappy, value: model.state.outcome)
    }
}

private extension SupportView {
    var form: some View {
        VStack(spacing: Spacing.l) {
            ScrollView {
                VStack(alignment: .leading, spacing: SettingsSpacing.section) {
                    topicSection

                    if let topic = model.state.fields.topic {
                        if topic.asksSince {
                            sinceSection
                        }

                        textSection(topic)

                        replySection
                    }
                }
                .padding(.vertical, Spacing.s)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)

            PrimaryButton(model.state.task.isRunning ? "送信中…" : "送信する") {
                send()
            }
            .disabled(!model.output.canSend)
        }
    }

    var topicSection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ContactStepTitle(1, "近いものを選んでください")

            VStack(spacing: 0) {
                ForEach(Array(SupportTopic.allCases.enumerated()), id: \.element) { index, topic in
                    if index > 0 {
                        Hairline()
                    }

                    SupportTopicRow(topic: topic, isSelected: model.state.fields.topic == topic) {
                        model.choose(topic)
                    }
                }
            }
            .card(cornerRadius: Radius.xl)
            .clipShape(.rect(cornerRadius: Radius.xl))
        }
    }

    var sinceSection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ContactStepTitle(2, "いつからですか", note: "任意")

            ScrollView(.horizontal) {
                HStack(spacing: Spacing.s) {
                    ForEach(SupportSince.allCases, id: \.self) { since in
                        ChipButton(since.title, isSelected: model.state.fields.since == since) {
                            model.choose(since)
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    var replySection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            SettingsFormCard(spacing: Spacing.s) {
                ContactEmailField(
                    text: Bindable(model.state).fields.email,
                    prompt: "お返事先のメールアドレス",
                    isInvalid: model.output.isEmailInvalid,
                    focus: $isEmailFocused
                )

                Text("入れていただくと、メールでお返事します。")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
            }

            ContactDeviceNote(text: model.input.device.text)
                .padding(.horizontal, Spacing.xxs)
        }
    }

    func textSection(_ topic: SupportTopic) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            ContactStepTitle(
                topic.asksSince ? 3 : 2,
                topic.needsText ? "知りたいこと" : "くわしく",
                note: topic.needsText
                    ? nil
                    : "任意"
            )

            ContactTextCard(
                text: Bindable(model.state).fields.text,
                placeholder: topic.placeholder,
                height: topic.needsText ? 120 : 72,
                isOverLimit: model.output.isOverLimit,
                focus: $isTextFocused
            )
        }
    }
}

private extension SupportView {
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
            SupportView(model: SupportModel(parts: parts, sender: ContactSender { _ in }))
        }
    }
}
