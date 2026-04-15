import ClerkKit
import Foundation
import StripeCore
import Supabase

/// Bootstraps Clerk, Supabase (with Clerk-issued JWT for RLS), and Stripe’s publishable key.
@MainActor
public final class MobileStackRuntime {
    public let configuration: MobileStackConfiguration
    public let supabase: SupabaseClient

    public init(configuration: MobileStackConfiguration) {
        self.configuration = configuration
        Clerk.configure(publishableKey: configuration.clerkPublishableKey)
        if !configuration.stripePublishableKey.isEmpty {
            STPAPIClient.shared.publishableKey = configuration.stripePublishableKey
        }
        let template = configuration.supabaseJWTTemplateName
        self.supabase = SupabaseClient(
            supabaseURL: configuration.supabaseURL,
            supabaseKey: configuration.supabaseAnonKey,
            options: SupabaseClientOptions(
                auth: .init(
                    accessToken: {
                        try await Task { @MainActor in
                            guard let session = Clerk.shared.session, session.status == .active else {
                                return nil
                            }
                            return try await session.getToken(.init(template: template))
                        }.value
                    }
                )
            )
        )
    }
}
