---
name: easy-log-swift-package-guide
description: >
  Use when integrating or testing EasyLog in a SwiftPM app, setting default
  log attributes, or choosing between Apple OSLog and PostHog Logs.
---

# Integrate EasyLog

## Select products

Check the consumer's manifest and existing SDK setup first. EasyLog uses Swift
6.4+ and supports iOS 15+, macOS 12+, watchOS 10+, tvOS 15+ and visionOS 1+.
Reuse an existing package reference. For sibling checkouts add
`.package(path: "../easy-log-swift-package")` to the package dependencies.

- Link `.product(name: "EasyLog", package: "easy-log-swift-package")` to each
  feature or test target that imports the protocol. Adjust the identity if
  the checkout directory has a different name.
- Link `EasyConsoleLog` or `EasyPostHogLog` from the same package to the app.
  Each adapter reexports `EasyLog`. Keep SDK imports in the app.
- When the app configures PostHog directly, link
  `.product(name: "PostHog", package: "posthog-ios")` there. Reuse a compatible
  4.x dependency or add the following to the package dependencies.

```swift
.package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
```

Keep any optional traits the app already needs.

## Inject the logger

In a feature such as `Checkout`, accept `any Log`. `Log` refines `Sendable`, so
custom loggers must protect any mutable state.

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

At the app entry point, choose one destination. For Apple unified logging use

```swift
import Checkout
import EasyConsoleLog

let log = EasyConsoleLog(subsystem: "com.example.shop", category: "Checkout")
log.setDefaultAttributes(["app": "Shop", "feature": "checkout"])

let checkout = Checkout(log: log)
checkout.submit(itemCount: 2)
checkout.submit(itemCount: 0)
```

For PostHog Logs, configure the shared SDK once at startup with the project's
token and regional host. Skip setup if the app already does this.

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

## Configure context

Call `setDefaultAttributes(_:)` on the instance you inject. Each call replaces
all defaults. Use separate instances for features with different contexts.
A record can override individual keys without affecting subsequent records.

```swift
log.info("Payment started", attributes: ["feature": "payment"])
log.info("Checkout resumed")
log.setDefaultAttributes([:])
```

The first message has `feature = payment`, the second has `feature = checkout`,
and the last call clears the defaults. Use JSON-compatible values. Defaults
also need to be `Sendable`. Avoid secrets and personal data in both fields
and messages. OSLog marks the formatted message private and omits invalid
entries. PostHog receives the original message and merged attributes via
`captureLog`. Respect the app's consent and filtering settings.

## Verify

Build the consuming target using only public imports. In Console, include info
messages and filter by subsystem and category. Private text can be hidden.
For PostHog, verify the app calls setup once. Do not send test data to a live
project. Use this in-memory example in a test executable that links `Checkout`
and `EasyLog`. The lock protects all mutable state, which is what makes
`@unchecked Sendable` valid here.

```swift
import Checkout
import EasyLog
import Foundation

final class RecordingLog: Log, @unchecked Sendable {
    typealias Record = (level: String, message: String, attributes: [String: Any])

    private let lock = NSLock()
    private var defaults: [String: any Sendable] = [:]
    private var storage: [Record] = []

    var records: [Record] {
        lock.withLock { storage }
    }

    func setDefaultAttributes(_ attributes: [String: any Sendable]) {
        lock.withLock { defaults = attributes }
    }

    func info(_ message: String, attributes: [String: Any]?) {
        append("info", message, attributes)
    }

    func error(_ message: String, attributes: [String: Any]?) {
        append("error", message, attributes)
    }

    private func append(_ level: String, _ message: String, _ attributes: [String: Any]?) {
        lock.withLock {
            var merged: [String: Any] = defaults
            merged.merge(attributes ?? [:]) { _, value in value }
            storage.append((level, message, merged))
        }
    }
}

let log = RecordingLog()
log.setDefaultAttributes(["app": "Shop"])
Checkout(log: log).submit(itemCount: 0)
assert(log.records.count == 1)
assert(log.records.first?.level == "error")
assert(log.records.first?.attributes["app"] as? String == "Shop")
assert(log.records.first?.attributes["item_count"] as? Int == 0)
```
