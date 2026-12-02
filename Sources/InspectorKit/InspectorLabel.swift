import DesignSystem
import SwiftUI

/// A standard caption-styled text label used across the inspector panel.
public struct InspectorLabel: View {
  let text: String
  @Environment(\.design) var ds

  public init(_ text: String) {
    self.text = text
  }

  public var body: some View {
    Text(text)
      .font(ds.typography.inspectorText)
      .foregroundStyle(ds.colors.textSecondary)
  }
}

#Preview {
  VStack(spacing: 8) {
    InspectorLabel("Label")
    InspectorLabel("Include Entities")
  }
  .padding()
}
