# OpenMobileStack — Configuration Guide (English)

This guide walks through wiring **Clerk**, **Supabase**, and **Stripe** into a new or existing **iOS 17+ / SwiftUI** app, and explains how **Clerk-issued JWTs** reach **Supabase RLS**.

> For the primary, more detailed walkthrough in Chinese, see [CONFIGURATION.zh-CN.md](./CONFIGURATION.zh-CN.md).

## 1. Add the Swift package

1. Create an **App** project (SwiftUI, iOS 17+).  
2. **File → Add Package Dependencies…** and add this repository (remote URL or **Add Local…** pointing at the folder that contains `Package.swift`).  
3. Link the **OpenMobileStack** product to your app target.  
4. Copy `MobileStack-Secrets.example.plist` to `MobileStack-Secrets.plist`, fill in real values, add the plist to the app target, and **do not commit** secrets.

## 2. Clerk

- Create an application in the [Clerk Dashboard](https://dashboard.clerk.com).  
- Copy the **Publishable key** into `CLERK_PUBLISHABLE_KEY`.  
- Complete the **Clerk ↔ Supabase** integration so Clerk can mint JWTs Supabase trusts. Note the **JWT template name** (often `supabase`) and put it in `CLERK_JWT_TEMPLATE_SUPABASE` (optional; defaults to `supabase`).  
- Configure OAuth / native providers as needed (Sign in with Apple, Google, etc.).

`MobileStackRuntime` calls `Clerk.configure(publishableKey:)` once. `MobileStackRootExperienceView` injects `Clerk.shared` for `AuthView` and `UserProfileView`.

## 3. Supabase

- Copy **Project URL** and **anon public** key from **Settings → API**.  
- Configure RLS policies using claims from the Clerk JWT (see Clerk + Supabase docs for claim shapes such as `sub`).  
- This template passes the Clerk token into supabase-swift via `SupabaseClientOptions.AuthOptions.accessToken`. When that is set, the `supabase.auth` namespace is **not** available—identity lives in **Clerk**.

Access the client in SwiftUI with `@Environment(\.mobileStackSupabase)`.

## 4. Stripe

- Add **Publishable key** (`pk_test_…` / `pk_live_…`) to the plist.  
- Create **PaymentIntents** only on a **server** or **Supabase Edge Function** using the Stripe **secret** key. Return `client_secret` to authenticated clients.  
- Present the sheet with `StripePaymentPresenter.presentPaymentSheet(...)`.  
- Leave `STRIPE_PUBLISHABLE_KEY` empty if you are not using Stripe yet.

## 5. App entry point

See [README.md](../README.md) and [Examples/OpenMobileStackDemo/DemoApp.swift](../Examples/OpenMobileStackDemo/DemoApp.swift). The pattern is:

1. Load `MobileStackConfiguration` (usually `loadSecretsPlist()`).  
2. `MobileStackRuntime(configuration:)` in `App.init()`.  
3. `MobileStackRootExperienceView(runtime: runtime) { … }` as the root view.

## 6. Troubleshooting

- **401 from Supabase**: verify Clerk JWT template name, Supabase JWT secret settings, and RLS.  
- **Clerk UI not working**: ensure `Clerk.configure` ran before UI and `environment(Clerk.shared)` is present (included in `MobileStackRootExperienceView`).  
- **Slow SPM resolve**: the Stripe iOS binary target is large; first resolve can take several minutes.

## License

The OpenMobileStack source is [MIT](../LICENSE). Third-party SDKs remain under their own licenses.
