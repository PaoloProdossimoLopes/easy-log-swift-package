**English** · [Português (Brasil)](i18n/README.pt-BR.md) · [Español](i18n/README.es.md)

# EasyLog

EasyLog is a Swift library in early development. Its only public function, `hello()`, prints `Hello, world!` to standard output. You can use it to check that your app links the package.

```swift
import EasyLog

hello()
```

## Local installation

Use Swift 6.4 or later. The example assumes that `Example` and `easy-log-swift-package` are sibling directories. Save the following manifest as `Example/Package.swift`.

```swift
// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "Example",
    dependencies: [
        .package(path: "../easy-log-swift-package")
    ],
    targets: [
        .executableTarget(
            name: "Example",
            dependencies: [
                .product(name: "EasyLog", package: "easy-log-swift-package")
            ]
        )
    ]
)
```

Put the first example in `Example/Sources/Example/main.swift`. From the `Example` directory, run the executable and check for `Hello, world!`.

```sh
swift run Example
```

### Coding agents

To install the [EasyLog integration guide](skills/easy-log-swift-package-guide/SKILL.md) from the consumer directory, run the following command with Node.js and npm installed.

```sh
npx skills add ../easy-log-swift-package --skill easy-log-swift-package-guide
```

For manual installation, copy the [guide directory](skills/easy-log-swift-package-guide) into your agent’s skills directory.

## Development

Run these commands from the EasyLog root. The [GitHub Actions workflow](.github/workflows/build_and_test_packages.yml) runs `swift test` on pull requests and on pushes to `main` and `develop`.

```sh
swift build
swift test
```
