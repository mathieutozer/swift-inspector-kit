import ProjectDescription

let project = Project(
  name: "InspectorKitExample",
  targets: [
    .target(
      name: "InspectorKitExample",
      destinations: .macOS,
      product: .app,
      bundleId: "com.example.inspectorkit.mac",
      deploymentTargets: .macOS("15.0"),
      infoPlist: .file(path: "Resources/Info-macOS.plist"),
      sources: ["Sources/**"],
      resources: ["Resources/Assets.xcassets"],
      dependencies: [.external(name: "InspectorKit")]
    )
  ]
)
