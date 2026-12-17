[English](../README.md) · [Português (Brasil)](README.pt-BR.md) · **Español**

# EasyLog

Usa `EasyLog` en una funcionalidad para registrar mensajes y errores. La app elige entre el sistema de registros unificados de Apple y PostHog Logs y define los atributos comunes una vez por instancia.

Requiere Swift 6.4+ y iOS 15+, macOS 12+, tvOS 15+, watchOS 10+ o visionOS 1+.

## Ejecuta el ejemplo de compra

Crea `Example` junto a `easy-log-swift-package`. Guarda el manifiesto en `Example/Package.swift`. La funcionalidad depende solo de `EasyLog`. Cada adaptador también permite usar `Log` en la app.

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

Ejecuta `swift run App` desde `Example`. En Consola, filtra por `com.example.shop` y `Checkout` e incluye los mensajes informativos. OSLog marca el mensaje completo como privado y el sistema puede ocultar el texto. Antes de ocultarlo, el error de carrito vacío incluye estos atributos.

```json
{"app":"Shop","feature":"checkout","item_count":0}
```

## Cambia el contexto

`setDefaultAttributes(_:)` sustituye todos los valores predeterminados de esa instancia. Los valores deben ser `Sendable`. Una clave de la llamada tiene prioridad solo en ese registro. Añade estas líneas a `main.swift` para registrar un pago, volver a la compra y borrar los valores predeterminados.

```swift
log.info("Payment started", attributes: ["feature": "payment"])
log.info("Checkout resumed")
log.setDefaultAttributes([:])
```

Usa instancias distintas para funcionalidades simultáneas con diferentes valores predeterminados. Envía mensajes con contenido y valores compatibles con JSON. OSLog omite entradas no válidas. Evita secretos y datos personales en todos los registros.

## Envía registros a PostHog Logs

Mantén `Checkout` sin cambios. Añade esta dependencia al paquete si la app configura directamente el [SDK de PostHog](https://posthog.com/docs/libraries/ios). Si ya hay una dependencia 4.x compatible, reutilízala con sus opciones activadas.

```swift
.package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
```

En el target `App`, sustituye el producto `EasyConsoleLog` por estos dos productos.

```swift
.product(name: "EasyPostHogLog", package: "easy-log-swift-package"),
.product(name: "PostHog", package: "posthog-ios")
```

Sustituye `main.swift` por el siguiente código. Usa el token del proyecto y el host de tu región. Llama a `setup` una vez al iniciar la app y omite ese paso si ya está configurado.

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

`EasyPostHogLog` pasa el mensaje y los atributos estructurados a `captureLog` sin la ocultación de OSLog. El SDK gestiona el consentimiento, los filtros y el envío por lotes. El retorno de `info` o `error` no confirma la entrega.

### Agentes de programación

Desde `Example`, instala la [guía de integración](../skills/easy-log-swift-package-guide/SKILL.md) con Node.js y npm o copia la [carpeta de la guía](../skills/easy-log-swift-package-guide) al directorio de skills del agente.

```sh
npx skills add ../easy-log-swift-package --skill easy-log-swift-package-guide
```

## Desarrollo

Ejecuta estos comandos en la raíz de EasyLog. El [flujo de CI](../.github/workflows/build_and_test_packages.yml) usa SwiftPM. Los tests no necesitan credenciales de PostHog.

```sh
swift build
swift test
xcodebuild -scheme EasyLog-Package -destination 'platform=macOS' -testPlan EasyLog test
```
