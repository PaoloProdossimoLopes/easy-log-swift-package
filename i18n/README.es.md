[English](../README.md) · [Português (Brasil)](README.pt-BR.md) · **Español**

# EasyLog

EasyLog es una biblioteca de Swift en una fase inicial de desarrollo. Su única función pública, `hello()`, imprime `Hello, world!` en la salida estándar. Puedes usarla para comprobar que tu aplicación está vinculada al paquete.

```swift
import EasyLog

hello()
```

## Instalación local

Usa Swift 6.4 o posterior. El ejemplo supone que las carpetas `Example` y `easy-log-swift-package` están en el mismo directorio. Guarda el siguiente manifiesto en `Example/Package.swift`.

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

Coloca el primer ejemplo en `Example/Sources/Example/main.swift`. Desde la carpeta `Example`, ejecuta el programa y comprueba que la salida sea `Hello, world!`.

```sh
swift run Example
```

### Agentes de programación

Para instalar la [guía de integración de EasyLog](../skills/easy-log-swift-package-guide/SKILL.md), ejecuta el siguiente comando desde la carpeta del proyecto consumidor con Node.js y npm instalados.

```sh
npx skills add ../easy-log-swift-package --skill easy-log-swift-package-guide
```

Para instalarla manualmente, copia la [carpeta de la guía](../skills/easy-log-swift-package-guide) al directorio de skills de tu agente.

## Desarrollo

Ejecuta estos comandos desde la raíz de EasyLog. El [flujo de trabajo de GitHub Actions](../.github/workflows/build_and_test_packages.yml) ejecuta `swift test` en las solicitudes de incorporación de cambios y en los envíos a `main` y `develop`.

```sh
swift build
swift test
```
