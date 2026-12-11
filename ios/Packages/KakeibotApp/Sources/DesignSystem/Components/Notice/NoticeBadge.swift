import SwiftUI

public struct NoticeBadge: View {
    let systemImage: String
    let tone: NoticeBanner.Tone
    let size: CGFloat

    public init(
        systemImage: String,
        tone: NoticeBanner.Tone = .info,
        size: CGFloat = 30
    ) {
        self.systemImage = systemImage
        self.tone = tone
        self.size = size
    }

    public var body: some View {
        Image(systemName: systemImage)
            .sansFont(.caption2, weight: .semibold)
            .foregroundStyle(tone.color)
            .frame(width: size, height: size)
            .background(tone.color.opacity(.subtle), in: Circle())
            .overlay {
                Circle()
                    .strokeBorder(tone.color.opacity(.muted), lineWidth: 0.6)
            }
    }
}
