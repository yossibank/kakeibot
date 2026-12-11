import SwiftUI

public enum Motion {
    public static let quick: Animation = .snappy(duration: 0.25)
    public static let pick: Animation = .spring(duration: 0.3)
    public static let page: Animation = .easeOut(duration: 0.2)
    public static let hint: Animation = .easeOut(duration: 0.3)
}
