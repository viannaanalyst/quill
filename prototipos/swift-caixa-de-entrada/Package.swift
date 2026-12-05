// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "CaixaDeEntrada",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "CaixaDeEntrada",
            path: "Sources/CaixaDeEntrada",
            resources: [.copy("Resources")]
        )
    ]
)
