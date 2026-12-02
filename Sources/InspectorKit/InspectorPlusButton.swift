import DesignSystem
import SwiftUI

/// Reusable circular plus button label matching the Sketch inspector styling.
public struct InspectorPlusButtonLabel: View {
  @Environment(\.design) var ds

  public init() {}

  public var body: some View {
    Image(systemName: "plus")
      .font(.system(size: 9, weight: .bold))
      .foregroundStyle(ds.colors.textSecondary)
      .frame(width: 18, height: 18)
      .background(
        Circle()
          .fill(ds.colors.inspectorFieldBackground)
      )
  }
}

/// A reusable circular plus button matching the inspector styling.
public struct InspectorPlusButton: View {
  let action: () -> Void

  public init(action: @escaping () -> Void) {
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      InspectorPlusButtonLabel()
    }
    .buttonStyle(.plain)
  }
}

#Preview {
  VStack(spacing: 12) {
    // Plain action button.
    InspectorPlusButton {
      print("Plus button tapped!")
    }

    // Menu variant — same circular label, opens a native menu.
    InspectorPlusMenu(options: ["Item 1", "Item 2"]) { selected in
      print("Selected: \(selected)")
    }
  }
  .padding()
}
