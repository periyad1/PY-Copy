// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PY-Copy",
    platforms: [
        .macOS(.v11)   // Big Sur+ → mendukung Intel & Apple Silicon
    ],
    targets: [
        .executableTarget(
            name: "PY-Copy",
            path: "Sources/PYCopy",
            linkerSettings: [
                .linkedFramework("DiskArbitration"),
                .linkedFramework("ServiceManagement"),
                .linkedFramework("UserNotifications")
            ]
        )
    ]
)
