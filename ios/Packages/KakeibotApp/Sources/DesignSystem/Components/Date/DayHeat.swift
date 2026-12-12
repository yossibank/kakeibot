import SwiftUI

public enum DayHeat {
    private static let floor = 0.05
    private static let range = 0.3

    public static func ratio(
        of expense: Int,
        peak: Int
    ) -> Double {
        guard peak > 0, expense > 0 else {
            return 0
        }

        return (Double(expense) / Double(peak)).squareRoot()
    }

    public static func color(_ ratio: Double) -> Color {
        ratio > 0 ? Palette.accent.opacity(floor + range * ratio) : .clear
    }
}
