// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "UserVault",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "UserVault",
            targets: ["UserVault"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.9.0"),
        .package(url: "https://github.com/realm/realm-swift.git", from: "10.47.0"),
    ],
    targets: [
        .target(
            name: "UserVault",
            dependencies: [
                "Alamofire",
                .product(name: "RealmSwift", package: "realm-swift")
            ],
            path: "UserVault"
        ),
        .testTarget(
            name: "UserVaultTests",
            dependencies: [
                "UserVault",
                "Alamofire",
                .product(name: "RealmSwift", package: "realm-swift")
            ],
            path: "UserVaultTests"
        ),
    ]
)
