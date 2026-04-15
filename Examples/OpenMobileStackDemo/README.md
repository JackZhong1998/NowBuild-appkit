# OpenMobileStack 示例应用

本目录 **不是**独立的 Xcode 工程，而是可复制到你自己项目中的入口代码。

## 步骤

1. 用 Xcode 新建 **App**（iOS 17+，SwiftUI）。
2. **File → Add Package Dependencies… → Add Local…**，选择仓库根目录（包含 `Package.swift` 的 `OpenMobileStack` 文件夹）。
3. 在 **Frameworks, Libraries, and Embedded Content** 中加入 `OpenMobileStack`。
4. 复制根目录的 `MobileStack-Secrets.example.plist` 为 `MobileStack-Secrets.plist`，填写密钥，并把文件勾选进 **Target Membership**。
5. 将 `DemoApp.swift` 中的 `@main` 应用结构合并到你的项目（删除 Xcode 自动生成的重复 `@main`）。

详细配置见仓库内 [配置指南（中文）](../../docs/CONFIGURATION.zh-CN.md) 与 [Configuration (English)](../../docs/CONFIGURATION.en.md)。
