import SwiftUI

public struct HalfDial: View {
    let progress: Double?
    let tint: Color
    let reserved: Double
    let reservedTint: Color?
    let days: Int
    let passedDays: Int?
    let scale: Scale

    public init(
        progress: Double? = nil,
        tint: Color = Palette.accent,
        reserved: Double = 0,
        reservedTint: Color? = nil,
        days: Int = 30,
        passedDays: Int? = nil,
        scale: Scale = .regular
    ) {
        self.progress = progress
        self.tint = tint
        self.reserved = reserved
        self.reservedTint = reservedTint
        self.days = max(days, 1)
        self.passedDays = passedDays
        self.scale = scale
    }

    public var body: some View {
        ZStack {
            arc(to: 1)
                .stroke(Palette.line, style: stroke)

            if let progress {
                arcs(spent: min(max(progress, 0), 1))
            }

            ticks
        }
        .aspectRatio(2, contentMode: .fit)
    }
}

public extension HalfDial {
    enum Scale: Sendable {
        case regular
        case compact
    }
}

private extension HalfDial {
    @ViewBuilder
    var ticks: some View {
        if let passedDays {
            let passed = min(max(passedDays, 0), days)

            HalfTicks(inset: scale.tickInset, count: days, range: passed..<days, length: scale.tick)
                .stroke(
                    Palette.accent.opacity(.soft),
                    style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
                )

            HalfTicks(
                inset: scale.tickInset,
                count: days,
                range: 0..<max(passed - 1, 0),
                length: scale.tick
            )
            .stroke(Palette.accentStrong, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))

            if passed > 0 {
                HalfTicks(
                    inset: scale.tickInset,
                    count: days,
                    range: (passed - 1)..<passed,
                    length: scale.todayTick
                )
                .stroke(
                    Palette.accentStrong,
                    style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                )
                .shadow(color: Palette.glow, radius: 4)
            }
        } else {
            HalfTicks(inset: scale.tickInset, count: days, range: 0..<days, length: scale.tick)
                .stroke(
                    Palette.accent.opacity(.medium),
                    style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
                )
        }
    }

    @ViewBuilder
    func arcs(spent: Double) -> some View {
        if reserved > 0 {
            ZStack {
                arc(from: spent, to: min(spent + reserved, 1))
                    .stroke((reservedTint ?? tint).opacity(.muted), style: stroke)

                if spent > 0 {
                    arc(to: spent)
                        .stroke(
                            Color.black,
                            style: StrokeStyle(
                                lineWidth: scale.width + Self.gap * 2,
                                lineCap: .round
                            )
                        )
                        .blendMode(.destinationOut)
                }
            }
            .compositingGroup()
        }

        if spent > 0 {
            arc(to: spent)
                .stroke(tint, style: stroke)
                .overlay {
                    arc(to: spent)
                        .stroke(Self.sheen(to: spent), style: stroke)
                }
                .shadow(color: tint.opacity(.muted), radius: 3, y: 1)
        }
    }
}

private extension HalfDial {
    static let gap: CGFloat = 2

    var stroke: StrokeStyle {
        StrokeStyle(lineWidth: scale.width, lineCap: .round)
    }

    static func sheen(to progress: Double) -> AngularGradient {
        AngularGradient(
            colors: [Color.white.opacity(.muted), Color.white.opacity(0)],
            center: .bottom,
            startAngle: .degrees(180),
            endAngle: .degrees(180 + 180 * max(progress, 0.01))
        )
    }

    func arc(from start: Double = 0, to end: Double) -> HalfArc {
        HalfArc(progress: end, start: start, inset: scale.width / 2)
    }
}

extension HalfDial.Scale {
    var width: CGFloat {
        self == .regular ? 10 : 7
    }

    var tick: CGFloat {
        self == .regular ? 7 : 4
    }

    var todayTick: CGFloat {
        self == .regular ? 13 : 8
    }

    var tickInset: CGFloat {
        self == .regular ? 24 : 16
    }
}

private struct HalfArc {
    let progress: Double
    let start: Double
    let inset: CGFloat
}

extension HalfArc: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.maxY)
        let radius = min(rect.width / 2, rect.height) - inset
        let end = Angle.degrees(180 + 180 * progress)

        return Path { path in
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(180 + 180 * start),
                endAngle: end,
                clockwise: false
            )
        }
    }
}

private struct HalfTicks {
    let inset: CGFloat
    let count: Int
    let range: Range<Int>
    let length: CGFloat
}

extension HalfTicks {
    static func point(
        from center: CGPoint,
        at angle: Double,
        radius: CGFloat
    ) -> CGPoint {
        let x = center.x + cos(angle) * radius
        let y = center.y + sin(angle) * radius
        return CGPoint(x: x, y: y)
    }
}

extension HalfTicks: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.maxY)
        let outer = min(rect.width / 2, rect.height) - inset
        let inner = outer - length

        return Path { path in
            for index in range {
                let angle = Double.pi + (Double(index) + 0.5) / Double(count) * .pi
                let start = Self.point(from: center, at: angle, radius: inner)
                let end = Self.point(from: center, at: angle, radius: outer)

                path.move(to: start)
                path.addLine(to: end)
            }
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        HalfDial()
            .frame(width: 290)

        HalfDial(progress: 0.4, reserved: 0.2, days: 31, passedDays: 18)
            .frame(width: 290)
    }
    .padding()
    .background(Palette.background)
}
