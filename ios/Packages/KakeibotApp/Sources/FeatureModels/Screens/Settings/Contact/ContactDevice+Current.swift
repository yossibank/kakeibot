import Core
import Foundation

public extension ContactDevice {
    static var current: ContactDevice {
        ContactDevice(
            model: DeviceName.modelName,
            system: systemVersion,
            app: Bundle.main.shortVersion
        )
    }
}

private extension ContactDevice {
    static var systemVersion: String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let base = "\(version.majorVersion).\(version.minorVersion)"
        return version.patchVersion > 0 ? "\(base).\(version.patchVersion)" : base
    }
}
