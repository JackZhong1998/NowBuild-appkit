import ClerkKit
import SwiftUI

/// Simple landing screen you can replace with your product home.
public struct DefaultHomeView: View {
    @Environment(Clerk.self) private var clerk

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("欢迎回来")
                    .font(.largeTitle.bold())
                if let email = clerk.user?.primaryEmailAddress?.emailAddress {
                    Text(email)
                        .foregroundStyle(.secondary)
                }
                Text(
                    "这是默认主页。把 `MobileStackMainShellView` 里的首页换成你自己的 SwiftUI 界面，或通过环境读取 `mobileStackSupabase` 调用数据库。"
                )
                .font(.body)
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
    }
}
