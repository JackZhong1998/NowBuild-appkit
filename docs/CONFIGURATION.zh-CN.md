# OpenMobileStack 配置指南（中文）

本文帮助你在 **全新或现有 iOS 工程** 中完成 Clerk、Supabase、Stripe 的配置，并理解 **Clerk JWT → Supabase RLS** 的数据流。按顺序操作即可。

## 目录

1. [创建 Xcode 工程并接入本包](#1-创建-xcode-工程并接入本包)  
2. [Clerk](#2-clerk)  
3. [Supabase 与 Clerk JWT](#3-supabase-与-clerk-jwt)  
4. [Stripe](#4-stripe)  
5. [运行与验证](#5-运行与验证)  
6. [常见问题](#6-常见问题)

---

## 1. 创建 Xcode 工程并接入本包

1. 打开 Xcode，**File → New → Project…**，选择 **App**，界面选 **SwiftUI**，最低版本 **iOS 17**。  
2. **File → Add Package Dependencies…**  
   - 若已推送到 Git：填入仓库 URL，版本选 **Up to Next Major**。  
   - 本地开发：选 **Add Local…**，指向包含 `Package.swift` 的 **OpenMobileStack** 根目录。  
3. 在 **Target → General → Frameworks, Libraries, and Embedded Content** 中添加 **OpenMobileStack**（Embed 选 *Do Not Embed* 即可，动态/静态由 SPM 处理）。  
4. 复制仓库中的 `MobileStack-Secrets.example.plist`，改名为 `MobileStack-Secrets.plist`，填入下文各服务的值。  
5. 在 Xcode 左侧选中该 plist，**File Inspector → Target Membership** 勾选你的 App。  
6. **不要将** `MobileStack-Secrets.plist` 提交到 Git（本仓库 `.gitignore` 已忽略）。

密钥字段说明：

| Key | 含义 |
|-----|------|
| `CLERK_PUBLISHABLE_KEY` | Clerk Publishable Key（`pk_` 开头） |
| `SUPABASE_URL` | 项目 URL，如 `https://xxxx.supabase.co` |
| `SUPABASE_ANON_KEY` | Supabase **anon / public** key（仅客户端使用，勿用 service_role） |
| `CLERK_JWT_TEMPLATE_SUPABASE` | Clerk 控制台里为 Supabase 准备的 **JWT 模板名称**；可省略，默认 `supabase` |
| `STRIPE_PUBLISHABLE_KEY` | Stripe Publishable Key（测试环境 `pk_test_`） |
| `PAYMENT_MERCHANT_DISPLAY_NAME` | PaymentSheet 上展示的商户名称 |

应用入口示例见仓库 [README](../README.md) 与 [Examples/OpenMobileStackDemo/DemoApp.swift](../Examples/OpenMobileStackDemo/DemoApp.swift)。

---

## 2. Clerk

### 2.1 控制台

1. 在 [Clerk Dashboard](https://dashboard.clerk.com) 创建应用。  
2. **API Keys** 中复制 **Publishable key**，写入 plist的 `CLERK_PUBLISHABLE_KEY`。  
3. 按产品需要打开登录方式（邮箱、手机号、OAuth等）。  
4. 若使用 **Sign in with Apple / Google** 等，在 Clerk 与各提供商控制台配置 Redirect URL；iOS 还需在 Xcode **Signing & Capabilities** 中增加对应能力（如 Sign in with Apple）。

### 2.2 与 Supabase 集成（JWT 模板）

Clerk 与 Supabase 的官方集成会生成面向 Supabase 的 JWT。请按 Clerk 文档完成 **Supabase 集成**（在 Clerk 侧连接你的 Supabase 项目），并确认 JWT 模板名称（常见为 `supabase`）。该名称必须与 plist 里 `CLERK_JWT_TEMPLATE_SUPABASE` 一致（缺省时按 `supabase` 处理）。

本库在创建 `SupabaseClient` 时使用：

- `Session.getToken(.init(template: "<你的模板名>"))`  
- 将得到的 JWT 作为 `Authorization: Bearer …` 发给 Supabase（由 supabase-swift 的 `auth.accessToken` 闭包完成）。

### 2.3 iOS 应用内行为

- `MobileStackRuntime` 在初始化时调用 `Clerk.configure(publishableKey:)`。  
- `MobileStackRootExperienceView` 会注入 `environment(Clerk.shared)`，供 Clerk自带的 `AuthView`、`UserProfileView` 使用。  
- **用户管理**：**账户** Tab 使用 Clerk 的 `UserProfileView`（资料、安全、登出等）；另有 **支付** Tab 用于粘贴测试用 `client_secret`。

---

## 3. Supabase 与 Clerk JWT

### 3.1 Supabase 控制台

1. 创建项目，在 **Settings → API** 复制 **Project URL** 与 **anon public** key。  
2. 在 **Authentication → Providers** 中按 Clerk 文档完成与 Clerk / JWT 相关的设置（使 Supabase 能验证 Clerk 签发的 JWT）。  
3. 在 **SQL** 中为业务表配置 **RLS（Row Level Security）**，用 `auth.jwt()->>'sub'` 等声明与 Clerk用户 id 的对应关系（具体 claims 以 Clerk JWT 模板为准）。

### 3.2 客户端注意事项

- 本库 **不**使用 Supabase Auth 的邮箱密码登录；`SupabaseClient` 配置了第三方 `accessToken` 后，`supabase.auth` 命名空间不可用（与 supabase-swift 行为一致）。身份以 **Clerk** 为准。  
- 在 SwiftUI 中通过 `@Environment(\.mobileStackSupabase)` 取客户端；未注入时为 `nil`。  
- 若需匿名访问部分表，仍依赖 Supabase RLS 与 anon key策略，请自行评估安全。

### 3.3 推荐最小验证

在 Supabase 建测试表 `public.notes`（示例），RLS 允许当前 JWT 用户读写自己的行，然后在首页用 `from("notes").select()` 拉取数据，确认无 401 / RLS 错误。

---

## 4. Stripe

### 4.1 控制台

1. [Stripe Dashboard](https://dashboard.stripe.com) 获取 **Publishable key**（测试 `pk_test_`），写入 plist。  
2. **切勿**在 iOS 客户端使用 **Secret key**。  
3. 在 **服务端**（你自己的后端或 **Supabase Edge Function**）用 Secret key 创建 `PaymentIntent`，将 `client_secret` 安全地返回给已登录用户（需自行鉴权，例如验证 Clerk session或 Supabase/自定义 JWT）。

### 4.2 客户端

调用 `StripePaymentPresenter.presentPaymentSheet(paymentIntentClientSecret:merchantDisplayName:completion:)`。`merchantDisplayName` 建议与 plist 中 `PAYMENT_MERCHANT_DISPLAY_NAME` 一致（代码里对应 `MobileStackConfiguration.paymentMerchantDisplayName`，也可用别名 `stripeMerchantDisplayName`）。

若你暂时不做支付，可将 `STRIPE_PUBLISHABLE_KEY` 留空；`MobileStackRuntime` 会跳过设置 Stripe。

### 4.3 Apple 合规

上架前需配置 **Apple Pay**（如使用）、隐私声明、以及应用内购买与实体商品/数字内容相关政策，请以 Apple 与 Stripe 最新文档为准。

---

## 5. 运行与验证

1. 选择模拟器或真机，**Run**。  
2. 未登录时应看到 Clerk **登录/注册**界面；登录成功后进入 Tab界面（首页 + 支付示例 + 账户）。  
3. 在 **账户** Tab 中测试资料与安全相关流程。  
4. 在首页或调试代码中调用 Supabase 查询，确认 RLS 与 JWT 正常。  
5. 用测试卡走通一次 PaymentIntent + Payment Sheet（需先实现服务端下发 `client_secret`）。

---

## 6. 常见问题

**Q：Supabase 请求401 / JWT invalid**  
A：检查 Clerk 是否已为 Supabase 配好集成与 JWT 模板；`SUPABASE_JWT_TEMPLATE` 是否与模板名一致；Supabase 侧 JWT 密钥/设置是否与 Clerk 文档一致。

**Q：登录界面空白或闪退**  
A：确认在首帧前已调用 `MobileStackRuntime`（内部会 `Clerk.configure`），且视图树上有 `environment(Clerk.shared)`（`MobileStackRootExperienceView` 已包含）。

**Q：能否只用 Clerk + Supabase，不接 Stripe？**  
A：可以。将 `STRIPE_PUBLISHABLE_KEY` 置空即可。

**Q：SwiftPM 解析很慢**  
A：Stripe iOS 仓库较大，首次 `resolve` 可能需数分钟，属正常现象。

---

更多 API 说明见仓库 [README](../README.md)。若你改进本模板，欢迎通过 Issue / PR 反馈。
