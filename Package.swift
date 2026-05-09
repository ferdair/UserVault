// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "UserVault",
    platforms: [
        .iOS(.v15)
    ],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.9.0")
    ],
    targets: [
        .target(
            name: "UserVault",
            dependencies: ["Alamofire"]
        ),
        .testTarget(
            name: "UserVaultTests",
            dependencies: ["UserVault", "Alamofire"]
        )
    ]
)
