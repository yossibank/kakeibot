public struct ContactDevice: Hashable, Sendable {
    public let model: String
    public let system: String
    public let app: String

    public init(
        model: String,
        system: String,
        app: String
    ) {
        self.model = model
        self.system = system
        self.app = app
    }
}

public extension ContactDevice {
    var parts: [String] {
        [model, "iOS \(system)", "アプリ \(app)"]
    }
}
