import InspectorKit
import SwiftUI

struct ActionsView: View {
  @State private var status = "Idle"

  var body: some View {
    InspectorSection("Generate Button") {
      InspectorRow(label: "Status", value: status)

      GenerateButton(label: "Generate", icon: "sparkles") {
        simulateGeneration()
      }

      GenerateButton(label: "Generate (Tinted)", icon: "wand.and.stars", tint: .purple) {
        simulateGeneration()
      }

      GenerateButton(label: "Generate (Disabled)", icon: "sparkles", disabled: true) {
        simulateGeneration()
      }
    }
  }

  private func simulateGeneration() {
    status = "Generating…"
    Task { @MainActor in
      try? await Task.sleep(for: .seconds(1))
      status = "Done"
    }
  }
}

#Preview {
  ScrollView {
    ActionsView()
      .padding(20)
  }
  .frame(width: 320, height: 400)
}

