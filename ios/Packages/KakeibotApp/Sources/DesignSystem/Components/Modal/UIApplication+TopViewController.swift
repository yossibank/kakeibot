import UIKit

public extension UIApplication {
    var topViewController: UIViewController? {
        let scene = connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }

        var top = scene?.keyWindow?.rootViewController

        while let presented = top?.presentedViewController {
            top = presented
        }

        return top
    }
}
