#if os(iOS)

import ClerkKitUI
import SwiftUI

/// Default two-tab shell: home + Clerk ``UserProfileView`` (account / security / sign-out).
public struct MobileStackMainShellView<Home: View>: View {
    private let homeTitle: String
    private let accountTitle: String
    private let homeSystemImage: String
    private let accountSystemImage: String
    private let home: Home

    public init(
        homeTitle: String = "首页",
        accountTitle: String = "账户",
        homeSystemImage: String = "house.fill",
        accountSystemImage: String = "person.crop.circle",
        @ViewBuilder home: () -> Home
    ) {
        self.homeTitle = homeTitle
        self.accountTitle = accountTitle
        self.homeSystemImage = homeSystemImage
        self.accountSystemImage = accountSystemImage
        self.home = home()
    }

    public var body: some View {
        TabView {
            NavigationStack {
                home
                    .navigationTitle(homeTitle)
            }
            .tabItem {
                Label(homeTitle, systemImage: homeSystemImage)
            }

            NavigationStack {
                UserProfileView(isDismissable: false)
            }
            .tabItem {
                Label(accountTitle, systemImage: accountSystemImage)
            }
        }
    }
}

#endif
