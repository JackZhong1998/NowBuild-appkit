import SwiftUI
import Supabase

public enum MobileStackSupabaseKey: EnvironmentKey {
    public static let defaultValue: SupabaseClient? = nil
}

public enum MobileStackConfigurationEnvKey: EnvironmentKey {
    public static let defaultValue: MobileStackConfiguration? = nil
}

extension EnvironmentValues {
    /// Shared Supabase client created by ``MobileStackRuntime``.
    public var mobileStackSupabase: SupabaseClient? {
        get { self[MobileStackSupabaseKey.self] }
        set { self[MobileStackSupabaseKey.self] = newValue }
    }

    /// Configuration used by支付示例等需要读取商户名的视图。
    public var mobileStackConfiguration: MobileStackConfiguration? {
        get { self[MobileStackConfigurationEnvKey.self] }
        set { self[MobileStackConfigurationEnvKey.self] = newValue }
    }
}

extension View {
    public func mobileStackSupabase(_ client: SupabaseClient) -> some View {
        environment(\.mobileStackSupabase, client)
    }

    public func mobileStackConfiguration(_ configuration: MobileStackConfiguration) -> some View {
        environment(\.mobileStackConfiguration, configuration)
    }
}
