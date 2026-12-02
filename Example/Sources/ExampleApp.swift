import SwiftUI

@main
struct ExampleApp: App {
  var body: some Scene {
    WindowGroup {
      RootView()
    }
    .windowStyle(.titleBar)
    .defaultSize(width: 880, height: 600)
  }
}
