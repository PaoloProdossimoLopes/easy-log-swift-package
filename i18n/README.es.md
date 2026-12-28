[English](../README.md) · [Português (Brasil)](README.pt-BR.md) · **Español**

# EasyLog

Usa la misma API de Swift para registrar mensajes y errores en la consola de Apple o en PostHog Logs.

Requiere Swift 6.4+ y iOS 15+, macOS 12+, tvOS 15+, watchOS 10+ o visionOS 1+.

| Producto | Función |
| --- | --- |
| `EasyLog` | Define el protocolo `Log` que comparten ambas integraciones. |
| `EasyConsoleLog` | Registra mensajes en la consola mediante OSLog. |
| `EasyPostHogLog` | Envía registros estructurados a PostHog Logs. |

## Instalación

### Xcode

1. Selecciona **File → Add Package Dependencies…** y pega `https://github.com/PaoloProdossimoLopes/easy-log-swift-package.git`.
2. En **Dependency Rule**, selecciona **Up to Next Major Version** y escribe `0.1.0`.
3. Añade `EasyConsoleLog` o `EasyPostHogLog` al target de la app.

### Swift Package Manager

En `Package.swift`, añade EasyLog a la lista `dependencies` del paquete.

```swift
.package(
    url: "https://github.com/PaoloProdossimoLopes/easy-log-swift-package.git",
    from: "0.1.0"
)
```

Añade el producto a la lista `dependencies` del target. Para usar PostHog, sustituye `EasyConsoleLog` por `EasyPostHogLog`.

```swift
.product(name: "EasyConsoleLog", package: "easy-log-swift-package")
```

## Uso

### Consola (OSLog)

```swift
import EasyConsoleLog

let log = EasyConsoleLog(subsystem: "com.example.app", category: "App")
log.info("App started")
log.error("Request failed", attributes: ["status": 500])
```

En Consola, filtra por `subsystem` y `category`. OSLog puede ocultar el texto de los mensajes porque EasyConsoleLog los marca como privados.

### PostHog Logs

[Configura el SDK de PostHog](https://posthog.com/docs/libraries/ios) una vez al iniciar la app. EasyPostHogLog usa `PostHogSDK.shared`.

```swift
import EasyPostHogLog

let log = EasyPostHogLog()
log.info("App started")
```

## Desarrollo

Ejecuta estos comandos en la raíz del repositorio.

```sh
swift build
swift test
xcodebuild -scheme EasyLog-Package -destination 'platform=macOS' -testPlan EasyLog test
```
