[English](../README.md) · **Português (Brasil)** · [Español](README.es.md)

# EasyLog

EasyLog é uma biblioteca Swift em fase inicial de desenvolvimento. Sua única função pública, `hello()`, imprime `Hello, world!` na saída padrão. Use essa chamada para verificar se o app está vinculado ao pacote.

```swift
import EasyLog

hello()
```

## Instalação local

Use o Swift 6.4 ou superior. O exemplo pressupõe que as pastas `Example` e `easy-log-swift-package` estejam no mesmo diretório. Salve o manifesto abaixo em `Example/Package.swift`.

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

Coloque o primeiro exemplo em `Example/Sources/Example/main.swift`. Na pasta `Example`, execute o programa e confira se a saída é `Hello, world!`.

```sh
swift run Example
```

### Agentes de programação

Para instalar o [guia de integração do EasyLog](../skills/easy-log-swift-package-guide/SKILL.md), execute o comando abaixo na pasta do projeto consumidor com Node.js e npm instalados.

```sh
npx skills add ../easy-log-swift-package --skill easy-log-swift-package-guide
```

Para instalar manualmente, copie a [pasta do guia](../skills/easy-log-swift-package-guide) para o diretório de skills do seu agente.

## Desenvolvimento

Execute estes comandos na raiz do EasyLog. O [workflow do GitHub Actions](../.github/workflows/build_and_test_packages.yml) executa `swift test` em pull requests e em pushes para `main` e `develop`.

```sh
swift build
swift test
```
