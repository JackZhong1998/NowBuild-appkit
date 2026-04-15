import OpenMobileStack
import SwiftUI

/// 1. 在 Xcode 中新建 **iOS App** 工程。
/// 2. **File → Add Package Dependencies…** 添加本地路径 `../..`（本仓库根目录，内含 `Package.swift`），产品勾选 **OpenMobileStack**。
/// 3. 将 `MobileStack-Secrets.example.plist` 复制为 `MobileStack-Secrets.plist`，填入真实密钥，并把该文件加入 App Target（不要提交到 git）。
/// 4. 用下面代码替换 Xcode 生成的 `App` 结构体（或合并到你的 `@main`）。
@main
struct OpenMobileStackDemoApp: App {
    @State private var runtime: MobileStackRuntime

    init() {
        let configuration = (try? MobileStackConfiguration.loadSecretsPlist()) ?? MobileStackConfiguration(
            clerkPublishableKey: "pk_test_REPLACE_ME",
            supabaseURL: URL(string: "https://example.supabase.co")!,
            supabaseAnonKey: "REPLACE_ME",
            supabaseJWTTemplateName: "supabase",
            stripePublishableKey: "",
            paymentMerchantDisplayName: "Demo"
        )
        _runtime = State(wrappedValue: MobileStackRuntime(configuration: configuration))
    }

    var body: some Scene {
        WindowGroup {
            MobileStackRootExperienceView(runtime: runtime) {
                DefaultHomeView()
            }
        }
    }
}
