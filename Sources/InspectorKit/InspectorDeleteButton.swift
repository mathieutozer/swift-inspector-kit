import DesignSystem
import SwiftUI

/// A standard circular delete/close button used in the inspector.
public struct InspectorDeleteButton: View {
  let action: () -> Void
  @Environment(\.design) var ds

  public init(action: @escaping () -> Void) {
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: "xmark.circle.fill")
        .font(ds.typography.inspectorSmall(11))
        .foregroundStyle(ds.colors.textSecondary.opacity(0.8))
        .contentShape(Circle())
    }
    .buttonStyle(.plain)
  }
}

#Preview {
  InspectorDeleteButton {
    print("Delete tapped")
  }
  .padding()
}
