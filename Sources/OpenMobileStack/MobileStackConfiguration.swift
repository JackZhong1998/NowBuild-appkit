import Foundation

/// Central configuration for Clerk, Supabase, and Stripe used by OpenMobileStack.
public struct MobileStackConfiguration: Sendable, Equatable {
    public var clerkPublishableKey: String
    public var supabaseURL: URL
    public var supabaseAnonKey: String
    /// Name of the Clerk JWT template used for Supabase Row Level Security (often `"supabase"`).
    public var supabaseJWTTemplateName: String
    public var stripePublishableKey: String
    /// Shown in the Stripe PaymentSheet (e.g. your app or company name).
    public var paymentMerchantDisplayName: String

    public init(
        clerkPublishableKey: String,
        supabaseURL: URL,
        supabaseAnonKey: String,
        supabaseJWTTemplateName: String = "supabase",
        stripePublishableKey: String,
        paymentMerchantDisplayName: String
    ) {
        self.clerkPublishableKey = clerkPublishableKey
        self.supabaseURL = supabaseURL
        self.supabaseAnonKey = supabaseAnonKey
        self.supabaseJWTTemplateName = supabaseJWTTemplateName
        self.stripePublishableKey = stripePublishableKey
        self.paymentMerchantDisplayName = paymentMerchantDisplayName
    }

    /// Alias for ``paymentMerchantDisplayName`` (Stripe / README 示例里常用此名称).
    public var stripeMerchantDisplayName: String {
        get { paymentMerchantDisplayName }
        set { paymentMerchantDisplayName = newValue }
    }
}

public enum MobileStackConfigurationLoaderError: Error {
    case missingPlistURL
    case invalidPlist
    case missingKey(String)
    case invalidURL(String)
}

extension MobileStackConfiguration {
    /// Loads configuration from a plist bundled with the app (see `Examples/.../MobileStack-Secrets.example.plist`).
    public static func load(fromPlistNamed name: String = "MobileStack-Secrets", bundle: Bundle = .main) throws
        -> MobileStackConfiguration
    {
        guard let url = bundle.url(forResource: name, withExtension: "plist") else {
            throw MobileStackConfigurationLoaderError.missingPlistURL
        }
        let data = try Data(contentsOf: url)
        guard let dict = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            as? [String: Any]
        else {
            throw MobileStackConfigurationLoaderError.invalidPlist
        }

        func req(_ key: String) throws -> String {
            guard let value = dict[key] as? String, !value.isEmpty else {
                throw MobileStackConfigurationLoaderError.missingKey(key)
            }
            return value
        }

        let supabaseURLString = try req("SUPABASE_URL")
        guard let supabaseURL = URL(string: supabaseURLString) else {
            throw MobileStackConfigurationLoaderError.invalidURL(supabaseURLString)
        }

        let jwtTemplate = (dict["CLERK_JWT_TEMPLATE_SUPABASE"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? "supabase"

        return MobileStackConfiguration(
            clerkPublishableKey: try req("CLERK_PUBLISHABLE_KEY"),
            supabaseURL: supabaseURL,
            supabaseAnonKey: try req("SUPABASE_ANON_KEY"),
            supabaseJWTTemplateName: jwtTemplate,
            stripePublishableKey: try req("STRIPE_PUBLISHABLE_KEY"),
            paymentMerchantDisplayName: try req("PAYMENT_MERCHANT_DISPLAY_NAME")
        )
    }

    /// Loads bundled `MobileStack-Secrets.plist` (same as ``load(fromPlistNamed: "MobileStack-Secrets")``).
    public static func loadSecretsPlist(bundle: Bundle = .main) throws -> MobileStackConfiguration {
        try load(fromPlistNamed: "MobileStack-Secrets", bundle: bundle)
    }
}
