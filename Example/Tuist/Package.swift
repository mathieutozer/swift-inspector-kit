// swift-tools-version: 6.0
import PackageDescription

#if TUIST
  import struct ProjectDescription.PackageSettings
  let packageSettings = PackageSettings(productTypes: [:])
#endif

let package = Package(
  name: "InspectorKitExampleDependencies",
  dependencies: [
    // The local InspectorKit package, two levels up from Example/Tuist/.
    .package(path: "../.."),
    // Not used by the example app itself, but InspectorKit's snapshot-test target depends
    // on it, and Tuist requires every dependency of a resolved package to be configured.
    .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.2"),
  ]
)
