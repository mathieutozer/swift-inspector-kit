import DesignSystem
import SwiftUI

/// Reusable layout group that aligns its child views vertically with leading alignment and spacing of 8.
///
/// On touch the group is a section's card: an inset-grouped list's cell, on the column's grouped
/// background, with its `SubsectionHeader` title above it.
public struct InspectorGroup<Content: View>: View {
  private let content: Content
  @Environment(\.design) private var ds

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  public var body: some View {
    if InspectorMetrics.isTouch {
      VStack(alignment: .leading, spacing: 8) {
        content
      }
      .padding(ds.spacing.inspectorCardPadding)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(
        ds.colors.inspectorCardBackground,
        in: RoundedRectangle(cornerRadius: ds.radius.inspectorCardCornerRadius))
    } else {
      VStack(alignment: .leading, spacing: 8) {
        content
      }
    }
  }
}

#Preview {
  InspectorGroup {
    Text("First Item")
    Text("Second Item")
  }
  .padding()
}
