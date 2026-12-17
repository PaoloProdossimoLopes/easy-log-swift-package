**English** · [Português (Brasil)](i18n/README.pt-BR.md) · [Español](i18n/README.es.md)

# EasyLog

Use `EasyLog` in a feature to record messages and errors. The app chooses Apple’s unified logging system or PostHog Logs and sets common attributes once per logger.

Requires Swift 6.4+ and iOS 15+, macOS 12+, tvOS 15+, watchOS 10+ or visionOS 1+.

## Run a checkout example

Create `Example` next to `easy-log-swift-package`. Save this manifest as `Example/Package.swift`. The feature links only `EasyLog`. Each adapter also makes `Log` available to the app.

```swift
// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "Example",
    platforms: [.macOS(.v12), .iOS(.v15)],
    dependencies: [
        .package(path: "../easy-log-swift-package")
    ],
    targets: [
        .target(name: "Checkout", dependencies: [
            .product(name: "EasyLog", package: "easy-log-swift-package")
        ]),
        .executableTarget(name: "App", dependencies: [
            "Checkout",
            .product(name: "EasyConsoleLog", package: "easy-log-swift-package")
        ])
    ]
)
```

**`Sources/Checkout/Checkout.swift`**

```swift
import EasyLog

public struct Checkout {
    private let log: any Log

    public init(log: any Log) {
        self.log = log
    }

    public func submit(itemCount: Int) {
        guard itemCount > 0 else {
            log.error("Empty cart", attributes: ["item_count": itemCount])
            return
        }
        log.info("Checkout started")
    }
}
```

**`Sources/App/main.swift`**

```swift
import Checkout
import EasyConsoleLog

let log = EasyConsoleLog(subsystem: "com.example.shop", category: "Checkout")
log.setDefaultAttributes(["app": "Shop", "feature": "checkout"])

let checkout = Checkout(log: log)
checkout.submit(itemCount: 2)
checkout.submit(itemCount: 0)
```

Run `swift run App` from `Example`. In Console, filter by `com.example.shop` and `Checkout` and include info messages. OSLog marks the entire message as private, so the system may hide the text. The empty cart error includes these attributes before redaction.

```json
{"app":"Shop","feature":"checkout","item_count":0}
```

## Change the context

`setDefaultAttributes(_:)` replaces all defaults on that instance. Values must be `Sendable`. A matching key in a call overrides its default for that record only. Append these lines to `main.swift` to log one payment, return to checkout, then clear all defaults.

```swift
log.info("Payment started", attributes: ["feature": "payment"])
log.info("Checkout resumed")
log.setDefaultAttributes([:])
```

Use separate instances for features that run concurrently with different defaults. Keep messages nonempty and use JSON-compatible values. OSLog skips invalid entries. Keep secrets and personal data out of all logs.

## Send records to PostHog Logs

Keep `Checkout` unchanged. Add the following dependency to the package if the app configures the [PostHog SDK](https://posthog.com/docs/libraries/ios) directly. Reuse any compatible 4.x dependency and its enabled traits.

```swift
.package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
```

In the `App` target, replace the `EasyConsoleLog` product with both products below.

```swift
.product(name: "EasyPostHogLog", package: "easy-log-swift-package"),
.product(name: "PostHog", package: "posthog-ios")
```

Replace `main.swift` with the following code. Use your project token and regional host. Call `setup` once at app startup and skip that step if already configured.

```swift
import Checkout
import EasyPostHogLog
import PostHog

let config = PostHogConfig(projectToken: "<project-token>", host: "https://us.i.posthog.com")
PostHogSDK.shared.setup(config)

let log = EasyPostHogLog()
log.setDefaultAttributes(["app": "Shop", "feature": "checkout"])
Checkout(log: log).submit(itemCount: 2)
```

`EasyPostHogLog` passes the message and structured attributes to `captureLog` without OSLog redaction. The SDK controls consent, filtering and batched delivery. Returning from `info` or `error` does not confirm delivery.

### Coding agents

From `Example`, install the [integration guide](skills/easy-log-swift-package-guide/SKILL.md) with Node.js and npm, or copy the [guide folder](skills/easy-log-swift-package-guide) into your agent’s skills directory.

```sh
npx skills add ../easy-log-swift-package --skill easy-log-swift-package-guide
```

## Development

Run these commands from the EasyLog root. The [CI workflow](.github/workflows/build_and_test_packages.yml) uses SwiftPM. Tests need no PostHog credentials.

```sh
swift build
swift test
xcodebuild -scheme EasyLog-Package -destination 'platform=macOS' -testPlan EasyLog test
```
