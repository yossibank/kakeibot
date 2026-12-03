import SwiftUI

public struct HalfDial: View {
    let progress: Double?
    let tint: Color
    let reserved: Double
    let pace: Double?
    let steps: Int

    public init(
        progress: Double? = nil,
        tint: Color = Palette.accent,
        reserved: Double = 0,
        pace: Double? = nil,
        steps: Int = 30
    ) {
        self.progress = progress
        self.tint = tint
        self.reserved = reserved
        self.pace = pace
        self.steps = max(steps, 1)
    }

    public var body: some View {
        ZStack {
            HalfArc(progress: 1)
                .stroke(Palette.line, style: StrokeStyle(lineWidth: Self.width, lineCap: .round))

            scale
        }
        .aspectRatio(2, contentMode: .fit)
        .overlay {
            if let pace {
                paceMark(pace)
            }
        }
    }
}

private extension HalfDial {
    var scale: some View {
        ZStack {
            if let progress {
                let clamped = min(max(progress, 0), 1)

                if reserved > 0 {
                    HalfArc(progress: min(clamped + reserved, 1), start: clamped)
                        .stroke(
                            tint.opacity(.muted),
                            style: StrokeStyle(lineWidth: Self.width, dash: [2, 3])
                        )
                }

                HalfArc(progress: clamped)
                    .stroke(
                        LinearGradient(
                            colors: [tint.opacity(.medium), tint],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        style: StrokeStyle(lineWidth: Self.width, lineCap: .round)
                    )
                    .shadow(color: tint.opacity(.muted), radius: 6, y: 2)
            }

            ticks(through: passedSteps)

            ticks(from: passedSteps + 1)
                .opacity(pace == nil ? 1 : Emphasis.muted.rawValue)
        }
    }

    func ticks(
        from first: Int = 0,
        through last: Int? = nil
    ) -> some View {
        let range = first...max(last ?? steps, first)
        let minor = (0...steps).filter(range.contains)
        let major = majorSteps.filter(range.contains)

        return ZStack {
            HalfTicks(count: steps, indices: minor, length: 6, inset: 20)
                .stroke(Palette.accent.opacity(.medium), lineWidth: 0.7)

            HalfTicks(count: steps, indices: major, length: 12, inset: 20)
                .stroke(Palette.accent, lineWidth: 1.4)
        }
    }

    func paceMark(_ pace: Double) -> some View {
        GeometryReader { proxy in
            let angle = CGFloat.pi + CGFloat(min(max(pace, 0), 1)) * .pi
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height)
            let radius = min(proxy.size.width / 2, proxy.size.height) - Self.width / 2

            Path { path in
                path.move(to: Self.point(from: center, at: angle, radius: radius - Self.needle))
                path.addLine(to: Self.point(from: center, at: angle, radius: radius + Self.needle))
            }
            .stroke(Palette.text, style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
    }
}

private extension HalfDial {
    static var width: CGFloat {
        8
    }

    static var needle: CGFloat {
        10
    }

    static var majorEvery: Int {
        5
    }

    var majorSteps: [Int] {
        let inner = stride(from: 0, to: steps, by: Self.majorEvery).filter { step in
            steps - step >= Self.majorEvery / 2 + 1
        }

        return inner + [steps]
    }

    var passedSteps: Int {
        guard let pace else {
            return steps
        }

        return Int((min(max(pace, 0), 1) * Double(steps)).rounded())
    }

    static func point(
        from center: CGPoint,
        at angle: CGFloat,
        radius: CGFloat
    ) -> CGPoint {
        CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
    }
}

private struct HalfArc {
    let progress: Double

    var start: Double = 0
}

extension HalfArc: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.maxY)
        let radius = min(rect.width / 2, rect.height) - 4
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
    let count: Int
    let indices: [Int]
    let length: CGFloat
    let inset: CGFloat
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
            for index in indices {
                let angle = Double.pi + Double(index) / Double(count) * .pi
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

        HalfDial(progress: 0.4, pace: 0.6, steps: 31)
            .frame(width: 290)
    }
    .padding()
    .background(Palette.background)
}
