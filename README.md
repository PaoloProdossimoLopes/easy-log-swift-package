**English** · [Português (Brasil)](i18n/README.pt-BR.md) · [Español](i18n/README.es.md)

# EasyLog

Use the same Swift API to log messages and errors to Apple’s console or PostHog Logs.

Requires Swift 6.4+ and iOS 15+, macOS 12+, tvOS 15+, watchOS 10+ or visionOS 1+.

| Product | Purpose |
| --- | --- |
| `EasyLog` | Defines the shared `Log` protocol. |
| `EasyConsoleLog` | Writes to the console using OSLog. |
| `EasyPostHogLog` | Sends structured logs to PostHog Logs. |

## Installation

### Xcode

1. Choose **File → Add Package Dependencies…** and paste `https://github.com/PaoloProdossimoLopes/easy-log-swift-package.git`.
2. Set **Dependency Rule** to **Up to Next Major Version** and enter `0.1.0`.
3. Add `EasyConsoleLog` or `EasyPostHogLog` to your app target.

### Swift Package Manager

In `Package.swift`, add EasyLog to the top-level `dependencies` array.

```swift
.package(
    url: "https://github.com/PaoloProdossimoLopes/easy-log-swift-package.git",
    from: "0.1.0"
)
```

Add the product to your target’s `dependencies` array. For PostHog, replace `EasyConsoleLog` with `EasyPostHogLog`.

```swift
.product(name: "EasyConsoleLog", package: "easy-log-swift-package")
```

## Usage

### Console (OSLog)

```swift
import EasyConsoleLog

let log = EasyConsoleLog(subsystem: "com.example.app", category: "App")
log.info("App started")
log.error("Request failed", attributes: ["status": 500])
```

Filter by subsystem and category in Console. OSLog may hide the message text because EasyConsoleLog marks it as private.

### PostHog Logs

[Configure the PostHog SDK](https://posthog.com/docs/libraries/ios) once at app startup. EasyPostHogLog uses `PostHogSDK.shared`.

```swift
import EasyPostHogLog

let log = EasyPostHogLog()
log.info("App started")
```

## Development

Run these commands from the repository root.

```sh
swift build
swift test
xcodebuild -scheme EasyLog-Package -destination 'platform=macOS' -testPlan EasyLog test
```
