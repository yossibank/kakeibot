import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension SyncView {
    var sharingSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle("共有する口座")
                .padding(.leading, Spacing.s)

            VStack(spacing: 0) {
                ForEach(model.input.shares, id: \.wallet.id) { item in
                    if item.wallet.id != model.input.shares.first?.wallet.id {
                        Hairline()
                    }

                    shareRow(item)
                }
            }
            .sharesTextScale(id: model.input.shares.map(\.wallet.name))
            .padding(.horizontal, Spacing.l)
            .card()
            .disabled(isSharingLocked)

            SettingsNote("同期のオン・オフに関係なく、口座ごとに共有できます。")

            steps
        }
    }

    var joinedSection: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SectionTitle("誘われた口座")
                .padding(.leading, Spacing.s)

            VStack(spacing: 0) {
                ForEach(model.input.joined, id: \.wallet.id) { item in
                    if item.wallet.id != model.input.joined.first?.wallet.id {
                        Hairline()
                    }

                    joinedRow(item)
                }
            }
            .sharesTextScale(id: model.input.joined.map(\.wallet.name))
            .padding(.horizontal, Spacing.l)
            .card()
            .disabled(isSharingLocked)

            SettingsNote("抜けると、この \(DeviceName.current) からその口座と記録が消えます。", kind: .caution)
        }
    }

    func leave(_ item: JoinedShare?) {
        guard let item else {
            return
        }

        model.perform {
            await $0.leave(item)
        }
    }

    func stopSharing(_ item: WalletShare?) {
        guard let item else {
            return
        }

        model.perform {
            await $0.stopSharing(item)
        }
    }

    func confirmInvitation() {
        model.perform {
            await $0.confirmInvitation()
        }
    }

    func inviteMore() {
        model.perform {
            await $0.inviteMore()
        }
    }
}

private extension SyncView {
    var steps: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            step(1, "「招待」から、相手に招待を送ります")
            step(2, "相手が、届いたリンクを開きます")
            step(3, "相手のかけいぼっとにこの口座が並び、一緒に記録できます")
        }
        .padding(.top, Spacing.s)
        .padding(.leading, Spacing.s)
    }

    func step(
        _ number: Int,
        _ text: String
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            Text("\(number)")
                .textFont(.caption2, weight: .bold)
                .foregroundStyle(Palette.accent)
                .frame(width: 20, height: 20)
                .overlay {
                    Circle()
                        .stroke(Palette.outline, lineWidth: 0.8)
                }

            Text(text)
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    func shareRow(_ item: WalletShare) -> some View {
        HStack(spacing: Spacing.m) {
            IconBadge(item.icon, size: 32)

            Text(item.wallet.name)
                .textFont(.subheadline)
                .foregroundStyle(Palette.text)
                .sharedTextScale()

            Spacer(minLength: 0)

            Button {
                guard item.isShared || isPro else {
                    model.state.presented.dialog.show(.offer(.share(item)))
                    return
                }

                model.perform {
                    await $0.open(item)
                }
            } label: {
                shareLabel(
                    isShared: item.isShared,
                    isWorking: model.state.task.isRunning(.sharing(item.wallet.id))
                )
            }
            .buttonStyle(.plain)
        }
        .frame(minHeight: 58)
    }

    func shareLabel(
        isShared: Bool,
        isWorking: Bool
    ) -> some View {
        Group {
            if isShared {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "person.2.fill")

                    Text("共有中")

                    Image(systemName: "chevron.right")
                        .textFont(.caption2, weight: .bold)
                }
                .textFont(.footnote, weight: .bold)
                .foregroundStyle(Palette.subtext)
            } else {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: "person.badge.plus")

                    Text("招待")
                }
                .textFont(.footnote, weight: .bold)
                .padding(.horizontal, Spacing.l)
                .frame(minHeight: 32)
                .goldBackground()
            }
        }
        .opacity(isWorking ? 0 : 1)
        .overlay {
            if isWorking {
                ProgressView()
                    .controlSize(.small)
                    .tint(isShared ? Palette.subtext : Palette.accent)
            }
        }
        .frame(minHeight: 32)
        .contentShape(Rectangle())
        .fixedSize()
    }

    func joinedRow(_ item: JoinedShare) -> some View {
        HStack(spacing: Spacing.m) {
            IconBadge(item.icon, size: 32)

            Text(item.wallet.name)
                .textFont(.subheadline)
                .foregroundStyle(Palette.text)
                .sharedTextScale()

            Spacer(minLength: 0)

            Button {
                model.state.presented.dialog.show(.leave(item))
            } label: {
                pill(
                    "抜ける",
                    systemImage: nil,
                    color: Palette.negative,
                    isFilled: false,
                    isWorking: model.state.task.isRunning(.sharing(item.wallet.id))
                )
            }
            .buttonStyle(.plain)
        }
        .frame(minHeight: 58)
    }

    func pill(
        _ title: String,
        systemImage: String?,
        color: Color,
        isFilled: Bool,
        isWorking: Bool
    ) -> some View {
        let fill = isFilled ? color.opacity(.muted) : .clear

        return HStack(spacing: Spacing.xs) {
            Text(title)

            if let systemImage {
                Image(systemName: systemImage)
                    .textFont(.caption2, weight: .bold)
            }
        }
        .textFont(.footnote, weight: .bold)
        .foregroundStyle(color)
        .opacity(isWorking ? 0 : 1)
        .overlay {
            if isWorking {
                ProgressView()
                    .controlSize(.small)
                    .tint(color)
            }
        }
        .padding(.horizontal, Spacing.l)
        .frame(minHeight: 32)
        .background(fill, in: Capsule())
        .overlay {
            Capsule()
                .stroke(color.opacity(.medium), lineWidth: 1)
        }
        .contentShape(Capsule())
        .fixedSize()
    }
}

private extension SyncView {
    var isSharingLocked: Bool {
        model.state.task.isRunning || !model.output.isAvailable
    }
}
