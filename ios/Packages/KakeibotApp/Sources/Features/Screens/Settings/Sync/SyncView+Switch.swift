import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension SyncView {
    static let onOptions: [CapsulePicker<Bool>.Option] = [
        .init("オフ", value: false),
        .init("オン", value: true)
    ]

    var canChange: Bool {
        model.input.isOn || model.output.isAvailable
    }

    var isSwitchLocked: Bool {
        let isRunning = model.state.task.isRunning(.switching)
        return isRunning || model.output.isSwitching || !canChange
    }

    var onBinding: Binding<Bool> {
        Binding {
            model.output.shownOn
        } set: { isOn in
            guard !isOn || isPro else {
                model.state.presented.dialog.show(.offer(.sync))
                return
            }

            turn(isOn)
        }
    }

    @ViewBuilder
    func status(_ progress: SyncProgress) -> some View {
        if progress.isProblem {
            warning(progress.message)
        } else {
            HStack(spacing: Spacing.s) {
                if progress.isBusy {
                    ProgressView()
                        .controlSize(.mini)
                } else {
                    Image(systemName: "checkmark.circle")
                        .foregroundStyle(Palette.accent)
                }

                Text(progress.message)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .textFont(.footnote)
            .foregroundStyle(Palette.subtext)
            .padding(.vertical, Spacing.m)
        }
    }

    func warning(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            Image(systemName: "exclamationmark.triangle")

            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .textFont(.footnote)
        .foregroundStyle(Palette.negative)
        .padding(.vertical, Spacing.m)
    }

    static func hasFinishedSyncing(
        from old: SyncProgress?,
        to new: SyncProgress?
    ) -> Bool {
        guard
            old?.isBusy == true,
            case .upToDate = new
        else {
            return false
        }

        return true
    }

    func turn(_ isOn: Bool) {
        guard model.request(isOn) else {
            return
        }

        model.perform {
            await $0.setOn(isOn)
        }
    }

    func unlock() {
        guard let offer = model.state.offer else {
            return
        }

        model.state.presented.dialog.close(.offer(offer))

        switch offer {
        case .sync:
            turn(true)

        case let .share(item):
            model.perform {
                await $0.open(item)
            }
        }
    }

    func useLocalData() {
        model.perform {
            await $0.useLocalData()
        }
    }

    func useCloudData() {
        model.perform {
            await $0.useCloudData()
        }
    }
}
