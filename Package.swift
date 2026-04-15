// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "OpenMobileStack",
    defaultLocalization: "zh-Hans",
    platforms: [
        .iOS(.v17),
    ],
    products: [
        .library(name: "OpenMobileStack", targets: ["OpenMobileStack"]),
    ],
    dependencies: [
        .package(url: "https://github.com/clerk/clerk-ios", from: "1.0.0"),
        .package(url: "https://github.com/supabase/supabase-swift", from: "2.0.0"),
        .package(url: "https://github.com/stripe/stripe-ios", from: "24.0.0"),
    ],
    targets: [
        .target(
            name: "OpenMobileStack",
            dependencies: [
                .product(name: "ClerkKit", package: "clerk-ios"),
                .product(name: "ClerkKitUI", package: "clerk-ios"),
                .product(name: "Supabase", package: "supabase-swift"),
                .product(name: "StripePaymentSheet", package: "stripe-ios"),
            ],
            path: "Sources/OpenMobileStack",
            swiftSettings: [
                .enableExperimentalFeature("StrictConcurrency"),
            ]
        ),
    ]
)
