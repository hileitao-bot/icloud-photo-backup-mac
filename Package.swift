// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "iCloudPhotoSyncMac",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "iCloudPhotoSyncMac", targets: ["iCloudPhotoSyncMac"])
    ],
    targets: [
        .executableTarget(
            name: "iCloudPhotoSyncMac",
            path: "Sources/iCloudPhotoSyncMac"
        )
    ]
)
