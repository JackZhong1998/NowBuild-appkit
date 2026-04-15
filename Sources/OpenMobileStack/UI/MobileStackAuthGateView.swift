#if os(iOS)

import ClerkKit
import ClerkKitUI
import SwiftUI

/// Shows ``AuthView`` when signed out, otherwise your main experience.
public struct MobileStackAuthGateView<Content: View>: View {
    @Environment(Clerk.self) private var clerk
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        Group {
            if clerk.user != nil {
                content
            } else {
                AuthView(isDismissable: false)
            }
        }
    }
}

#endif
