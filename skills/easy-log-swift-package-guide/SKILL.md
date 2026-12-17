---
name: easy-log-swift-package-guide
description: >
  Use this guide only when adding EasyLog to a SwiftPM consumer or verifying
  that the consumer can import EasyLog and call its public API.
---

# EasyLog

## Link the local package

Use Swift 6.4 or later. Locate the EasyLog checkout and check its manifest.
If it is missing, ask for the checkout path. The examples assume the two
packages are siblings.

Add this entry to the consumer's package dependencies. Adjust the path
relative to the consumer's `Package.swift`.

```swift
.package(path: "../easy-log-swift-package")
```

Add the product to the dependencies of the target that imports EasyLog.
If the checkout directory has a different name, use its SwiftPM identity
for `package`.

```swift
.product(name: "EasyLog", package: "easy-log-swift-package")
```

## Verify the import

Build the consuming target. To verify the integration in an executable,
run this code from its entry point.

```swift
import EasyLog

hello()
```

Expect `Hello, world!` on standard output. The current API only prints this
fixed greeting. If the task requires custom messages or log levels, check
the public declarations in `Sources/EasyLog` before proposing any calls.
