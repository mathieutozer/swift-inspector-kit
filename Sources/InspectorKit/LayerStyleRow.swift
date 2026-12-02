import DesignSystem
import SwiftUI

/// A row showing a layer style selector matching shot2.png.
public struct LayerStyleRow: View {
  let styleName: String
  let onSwap: () -> Void
  @Environment(\.design) var ds

  public init(styleName: String = "No Layer Style", onSwap: @escaping () -> Void = {}) {
    self.styleName = styleName
    self.onSwap = onSwap
  }

  public var body: some View {
    HStack(spacing: ds.spacing.sm) {
      Image(systemName: "paintbrush")
        .font(.system(size: 11))
        .foregroundStyle(ds.colors.textSecondary)
      
      Text(styleName)
        .font(ds.typography.inspectorText)
        .foregroundStyle(styleName == "No Layer Style" ? ds.colors.textTertiary : ds.colors.textPrimary)
      
      Spacer()
      
      Button {
        onSwap()
      } label: {
        Image(systemName: "arrow.left.and.right")
          .font(.system(size: 10))
          .foregroundStyle(ds.colors.textSecondary)
      }
      .buttonStyle(.plain)
    }
    .padding(.horizontal, ds.spacing.inspectorFieldHorizontalPadding)
    .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
    .background(
      RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
        .fill(ds.colors.inspectorFieldBackground)
    )
    .overlay(
      RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
        .strokeBorder(Color.clear, lineWidth: 0.0)
    )
  }
}

#Preview {
  VStack(spacing: 8) {
    LayerStyleRow(styleName: "No Layer Style")
    LayerStyleRow(styleName: "Header Text Style")
  }
  .padding()
  .frame(width: 320)
}
