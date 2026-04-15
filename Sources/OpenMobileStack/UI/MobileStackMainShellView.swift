#if os(iOS)

import ClerkKit
import ClerkKitUI
import SwiftUI

private enum MainTab: Hashable {
    case home
    case billing
    case account
}

/// Tab shell: 首页 / 支付示例 / Clerk 用户中心。
public struct MobileStackMainShellView<Home: View>: View {
    @Environment(\.mobileStackConfiguration) private var configuration
    private let home: Home
    @State private var selected: MainTab = .home
    @State private var paymentClientSecret: String = ""
    @State private var paymentMessage: String?

    public init(@ViewBuilder home: () -> Home) {
        self.home = home()
    }

    public var body: some View {
        TabView(selection: $selected) {
            NavigationStack {
                home
                    .navigationTitle("首页")
            }
            .tabItem { Label("首页", systemImage: "house.fill") }
            .tag(MainTab.home)

            NavigationStack {
                billingPlaceholder
                    .navigationTitle("支付")
            }
            .tabItem { Label("支付", systemImage: "creditcard.fill") }
            .tag(MainTab.billing)

            NavigationStack {
                UserProfileView(isDismissable: false)
                    .navigationTitle("账户")
            }
            .tabItem { Label("账户", systemImage: "person.crop.circle") }
            .tag(MainTab.account)
        }
    }

    private var billingPlaceholder: some View {
        Form {
            Section {
                Text(
                    "Stripe PaymentSheet 需要服务端创建 PaymentIntent 并返回 `client_secret`。请在你的后端（或 Supabase Edge Function）完成这一步，再把密钥粘贴到下方进行真机测试。"
                )
                .font(.footnote)
                .foregroundStyle(.secondary)
            }

            Section("测试用 client secret") {
                TextField("pi_..._secret_...", text: $paymentClientSecret)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button("打开 PaymentSheet") {
                    runPaymentSheet()
                }
                .disabled(paymentClientSecret.isEmpty || (configuration?.paymentMerchantDisplayName.isEmpty ?? true))
            }

            if let paymentMessage {
                Section {
                    Text(paymentMessage)
                        .font(.footnote)
                }
            }
        }
    }

    private func runPaymentSheet() {
        #if canImport(UIKit)
        guard let name = configuration?.paymentMerchantDisplayName, !name.isEmpty else {
            paymentMessage = "缺少商户显示名称（配置里的 paymentMerchantDisplayName）。"
            return
        }
        StripePaymentPresenter.presentPaymentSheet(
            paymentIntentClientSecret: paymentClientSecret,
            merchantDisplayName: name
        ) { result in
            switch result {
            case .completed:
                paymentMessage = "支付流程已完成。"
            case .canceled:
                paymentMessage = "用户取消了支付。"
            case .failed(let error):
                paymentMessage = error.localizedDescription
            }
        }
        #else
        paymentMessage = "当前平台不支持 UIKit PaymentSheet。"
        #endif
    }
}

#endif
