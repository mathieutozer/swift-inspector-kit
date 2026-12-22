// swift-tools-version: 6.0

import PackageDescription

let package = Package(
  name: "InspectorKit",
  platforms: [
    .macOS(.v15),
    .visionOS(.v2),
    .iOS(.v17),
  ],
  products: [
    .library(
      name: "InspectorKit",
      targets: ["InspectorKit"]
    )
  ],
  dependencies: [
    .package(url: "https://github.com/mathieutozer/swift-design-system.git", from: "0.1.1"),
    .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.2"),
  ],
  targets: [
    .target(
      name: "InspectorKit",
      dependencies: [
        .product(name: "DesignSystem", package: "swift-design-system")
      ]
    ),
    .testTarget(
      name: "InspectorKitSnapshotTests",
      dependencies: [
        "InspectorKit",
        .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
      ],
      exclude: ["__Snapshots__"]
    ),
  ]
)
