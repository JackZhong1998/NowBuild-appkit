# OpenMobileStack

面向开源的 **iOS（SwiftUI）** 脚手架库：集成 **Clerk** 登录与用户资料、**Supabase** 数据访问（使用 Clerk 签发的 JWT 走 RLS）、以及 **Stripe Payment Sheet** 的客户端封装。默认提供 **首页 + 账户（Clerk UserProfile）** 双 Tab 结构。

- **中文配置（主）**：[docs/CONFIGURATION.zh-CN.md](docs/CONFIGURATION.zh-CN.md)  
- **English setup**：[docs/CONFIGURATION.en.md](docs/CONFIGURATION.en.md)  
- **示例入口**：[Examples/OpenMobileStackDemo/DemoApp.swift](Examples/OpenMobileStackDemo/DemoApp.swift)

## 环境要求

- iOS **17+**
- Xcode **16+**（与 [Clerk iOS SDK](https://github.com/clerk/clerk-ios) 一致）
- Swift **5.10+**

在 Xcode 中 **File → Open** 打开本仓库根目录的 `Package.swift`，选择 **iOS** 模拟器或真机进行编译。本包仅面向 iOS，命令行 `swift build` 在默认宿主环境下可能无法通过（Stripe / Clerk 依赖 UIKit）。

## 快速开始

### 1. 添加 Swift Package

在 Xcode：**File → Add Package Dependencies…**

- 远程：`https://github.com/<你的账号>/OpenMobileStack`（推送到 GitHub 后）  
- 或 **Add Local…** 选择本仓库根目录。

产品依赖：`OpenMobileStack`。

### 2. 密钥文件

复制 `MobileStack-Secrets.example.plist` → `MobileStack-Secrets.plist`，填入 Clerk / Supabase / Stripe 的配置，并把该 plist **加入 App Target**。请勿将含真实密钥的文件提交到版本库（已在 `.gitignore` 中忽略 `MobileStack-Secrets.plist`）。

### 3. 应用入口

在 `App.init()` 中创建 ``MobileStackRuntime``（内部会调用 `Clerk.configure`、配置 Supabase 的 `accessToken` 闭包、以及 Stripe publishable key），然后用 ``MobileStackRootExperienceView`` 包裹你的首页：

```swift
import OpenMobileStack
import SwiftUI

@main
struct MyApp: App {
    private let runtime: MobileStackRuntime

    init() {
        let config = try! MobileStackConfiguration.loadSecretsPlist()
        runtime = MobileStackRuntime(configuration: config)
    }

    var body: some Scene {
        WindowGroup {
            MobileStackRootExperienceView(supabase: runtime.supabase) {
                DefaultHomeView() // 或你自己的首页
            }
        }
    }
}
```

### 4. 在任意 SwiftUI 视图中使用 Supabase

```swift
@Environment(\.mobileStackSupabase) private var supabase

func load() async {
    guard let supabase else { return }
    // let rows = try await supabase.from("notes").select().execute() ...
}
```

### 5. 拉起 Stripe 收银台

仅在 **服务端**（或 Supabase Edge Function）创建 `PaymentIntent`，把返回的 `client_secret` 交给客户端：

```swift
StripePaymentPresenter.presentPaymentSheet(
    paymentIntentClientSecret: secret,
    merchantDisplayName: runtime.configuration.stripeMerchantDisplayName
) { result in
    // handle PaymentSheetResult
}
```

## 模块一览

| 类型 | 说明 |
|------|------|
| `MobileStackConfiguration` | 从 plist 或代码加载密钥与 URL |
| `MobileStackRuntime` | 一次性初始化 Clerk / Supabase / Stripe |
| `MobileStackAuthGateView` | 未登录展示 Clerk `AuthView` |
| `MobileStackMainShellView` | 默认「首页 + 支付示例 + 账户」Tab |
| `MobileStackRootExperienceView` | 上述组合并注入 `Clerk` 与 Supabase 环境 |
| `DefaultHomeView` | 可替换的示例首页 |
| `StripePaymentPresenter` | 弹出 Payment Sheet |

## 协议与第三方许可

本仓库源码使用 [MIT License](LICENSE)。Clerk、Supabase、Stripe 等 SDK 遵循各自许可证；分发应用时请在应用内或关于页面保留相应说明。

---

## English summary

**OpenMobileStack** is a SwiftPM library that wires **Clerk** (auth + built-in profile UI), **Supabase** (PostgREST/Storage/Functions/Realtime using a Clerk JWT via `SupabaseClientOptions.AuthOptions.accessToken`), and **Stripe Payment Sheet** helpers. Defaults: **Home + Billing demo + Account** tabs.

- **Full setup (EN)** → [docs/CONFIGURATION.en.md](docs/CONFIGURATION.en.md)  
- **Full setup (中文)** → [docs/CONFIGURATION.zh-CN.md](docs/CONFIGURATION.zh-CN.md)
