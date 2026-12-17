[English](../README.md) · **Português (Brasil)** · [Español](README.es.md)

# EasyLog

Use `EasyLog` em uma funcionalidade para registrar mensagens e erros. O app escolhe entre o sistema de logs unificados da Apple e o PostHog Logs e define os atributos comuns uma vez por logger.

Requer Swift 6.4+ e iOS 15+, macOS 12+, tvOS 15+, watchOS 10+ ou visionOS 1+.

## Execute o exemplo de checkout

Crie `Example` ao lado de `easy-log-swift-package`. Salve o manifesto abaixo em `Example/Package.swift`. A funcionalidade depende apenas de `EasyLog`. Cada adaptador também disponibiliza `Log` para o app.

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

Execute `swift run App` em `Example`. No Console, filtre por `com.example.shop` e `Checkout` e inclua as mensagens de nível informativo. O OSLog marca a mensagem inteira como privada e o sistema pode ocultar o texto. Antes da ocultação, o erro de carrinho vazio inclui os seguintes atributos.

```json
{"app":"Shop","feature":"checkout","item_count":0}
```

## Altere o contexto

`setDefaultAttributes(_:)` substitui todos os padrões da instância. Os valores devem ser `Sendable`. Uma chave passada na chamada sobrescreve o padrão só naquele registro. Acrescente estas linhas a `main.swift` para registrar um pagamento, voltar ao checkout e limpar os padrões.

```swift
log.info("Payment started", attributes: ["feature": "payment"])
log.info("Checkout resumed")
log.setDefaultAttributes([:])
```

Use instâncias separadas para funcionalidades simultâneas com padrões diferentes. Envie mensagens não vazias e valores compatíveis com JSON. O OSLog ignora entradas inválidas. Evite segredos e dados pessoais em todos os registros.

## Envie registros ao PostHog Logs

Mantenha `Checkout` como está. Adicione a dependência abaixo ao pacote se o app configurar o [SDK do PostHog](https://posthog.com/docs/libraries/ios) diretamente. Reutilize uma dependência 4.x compatível e seus recursos habilitados, se houver.

```swift
.package(url: "https://github.com/PostHog/posthog-ios.git", from: "4.5.10", traits: [])
```

No target `App`, substitua o produto `EasyConsoleLog` pelos dois produtos abaixo.

```swift
.product(name: "EasyPostHogLog", package: "easy-log-swift-package"),
.product(name: "PostHog", package: "posthog-ios")
```

Substitua `main.swift` pelo código abaixo. Use o token do projeto e o host da sua região. Chame `setup` uma única vez na inicialização do app e pule essa etapa se o SDK já estiver configurado.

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

`EasyPostHogLog` passa a mensagem e os atributos estruturados para `captureLog` sem a ocultação do OSLog. O SDK gerencia o consentimento, os filtros e o envio em lotes. O retorno de `info` ou `error` não confirma a entrega.

### Agentes de programação

Em `Example`, instale o [guia de integração](../skills/easy-log-swift-package-guide/SKILL.md) com Node.js e npm ou copie a [pasta do guia](../skills/easy-log-swift-package-guide) para o diretório de skills do agente.

```sh
npx skills add ../easy-log-swift-package --skill easy-log-swift-package-guide
```

## Desenvolvimento

Execute estes comandos na raiz do EasyLog. O [workflow de CI](../.github/workflows/build_and_test_packages.yml) usa SwiftPM. Os testes dispensam credenciais do PostHog.

```sh
swift build
swift test
xcodebuild -scheme EasyLog-Package -destination 'platform=macOS' -testPlan EasyLog test
```
