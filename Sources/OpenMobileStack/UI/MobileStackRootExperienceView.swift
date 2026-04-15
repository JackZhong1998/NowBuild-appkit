#if os(iOS)

import ClerkKit
import SwiftUI
import Supabase

/// One-shot composition: auth gate → tab shell with your home view and Clerk profile.
///
/// Injects `environment(Clerk.shared)` for ``AuthView`` / ``UserProfileView``. Create ``MobileStackRuntime`` in `App.init()` before the first frame.
public struct MobileStackRootExperienceView<Home: View>: View {
    private let runtime: MobileStackRuntime
    private let home: Home

    public init(runtime: MobileStackRuntime, @ViewBuilder home: () -> Home) {
        self.runtime = runtime
        self.home = home()
    }

    public var body: some View {
        MobileStackAuthGateView {
            MobileStackMainShellView {
                home
            }
        }
        .mobileStackSupabase(runtime.supabase)
        .mobileStackConfiguration(runtime.configuration)
        .environment(Clerk.shared)
    }
}

#endif
