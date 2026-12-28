[English](../README.md) · **Português (Brasil)** · [Español](README.es.md)

# EasyLog

Use a mesma API em Swift para registrar mensagens e erros no console da Apple ou no PostHog Logs.

Requer Swift 6.4+ e iOS 15+, macOS 12+, tvOS 15+, watchOS 10+ ou visionOS 1+.

| Produto | Finalidade |
| --- | --- |
| `EasyLog` | Define o protocolo `Log` comum às duas integrações. |
| `EasyConsoleLog` | Registra mensagens no console via OSLog. |
| `EasyPostHogLog` | Envia logs estruturados ao PostHog Logs. |

## Instalação

### Xcode

1. Acesse **File → Add Package Dependencies…** e cole `https://github.com/PaoloProdossimoLopes/easy-log-swift-package.git`.
2. Em **Dependency Rule**, selecione **Up to Next Major Version** e digite `0.2.0`.
3. Adicione `EasyConsoleLog` ou `EasyPostHogLog` ao target do app.

### Swift Package Manager

No `Package.swift`, adicione o EasyLog à lista `dependencies` do pacote.

```swift
.package(
    url: "https://github.com/PaoloProdossimoLopes/easy-log-swift-package.git",
    from: "0.2.0"
)
```

Adicione o produto à lista `dependencies` do target. Para usar o PostHog, troque `EasyConsoleLog` por `EasyPostHogLog`.

```swift
.product(name: "EasyConsoleLog", package: "easy-log-swift-package")
```

## Uso

### Console (OSLog)

```swift
import EasyConsoleLog

let log = EasyConsoleLog(subsystem: "com.example.app", category: "App")
log.info("App started")
log.error("Request failed", attributes: ["status": 500])
```

No Console, filtre por `subsystem` e `category`. O OSLog pode ocultar o texto das mensagens porque o EasyConsoleLog as marca como privadas.

### PostHog Logs

[Configure o SDK do PostHog](https://posthog.com/docs/libraries/ios) uma vez ao iniciar o app. O EasyPostHogLog usa `PostHogSDK.shared`.

```swift
import EasyPostHogLog

let log = EasyPostHogLog()
log.info("App started")
```

## Desenvolvimento

Execute estes comandos na raiz do repositório.

```sh
swift build
swift test
xcodebuild -scheme EasyLog-Package -destination 'platform=macOS' -testPlan EasyLog test
```
