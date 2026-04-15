#if canImport(UIKit)
import StripePaymentSheet
import UIKit

/// Presents Stripe PaymentSheet from the key window. Requires a **PaymentIntent** or **SetupIntent** `client_secret` from your backend.
public enum StripePaymentPresenter {
    public static func presentPaymentSheet(
        paymentIntentClientSecret: String,
        merchantDisplayName: String,
        completion: @escaping (PaymentSheetResult) -> Void
    ) {
        guard let controller = topViewController() else {
            completion(.failed(error: PresentationError.noKeyWindow))
            return
        }

        var configuration = PaymentSheet.Configuration()
        configuration.merchantDisplayName = merchantDisplayName
        configuration.allowsDelayedPaymentMethods = true

        let sheet = PaymentSheet(paymentIntentClientSecret: paymentIntentClientSecret, configuration: configuration)
        sheet.present(from: controller, completion: completion)
    }

    private static func topViewController(base: UIViewController? = nil) -> UIViewController? {
        let baseVC: UIViewController?
        if let base {
            baseVC = base
        } else {
            let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let keyWindow = scenes.first(where: { $0.activationState == .foregroundActive })?.keyWindow
                ?? scenes.first?.keyWindow
            baseVC = keyWindow?.rootViewController
        }

        if let nav = baseVC as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }
        if let tab = baseVC as? UITabBarController, let selected = tab.selectedViewController {
            return topViewController(base: selected)
        }
        if let presented = baseVC?.presentedViewController {
            return topViewController(base: presented)
        }
        return baseVC
    }

    public enum PresentationError: LocalizedError {
        case noKeyWindow

        public var errorDescription: String? {
            switch self {
            case .noKeyWindow:
                return "无法找到用于展示支付界面的顶层视图控制器。"
            }
        }
    }
}
#endif
