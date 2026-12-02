import DesignSystem
import SwiftUI

/// A pill-shaped toggle chip — tap to select/deselect. Unlike `InspectorChip` (a menu-trigger
/// that pops a picker to replace its own label) or `InspectorOptionButton` (a grid card), this is
/// a plain boolean toggle rendered as a small pill, for filter/facet-style multi-select rows.
public struct InspectorToggleChip: View {
  let title: String
  let isSelected: Bool
  let action: () -> Void

  @Environment(\.design) var ds

  public init(_ title: String, isSelected: Bool, action: @escaping () -> Void) {
    self.title = title
    self.isSelected = isSelected
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Text(title)
        .font(ds.typography.inspectorText)
        .foregroundStyle(isSelected ? Color.white : ds.colors.textSecondary)
        .padding(.horizontal, ds.spacing.sm)
        .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
        .background(
          Capsule()
            .fill(isSelected ? ds.colors.accent : ds.colors.inspectorFieldBackground)
        )
        .overlay(
          Capsule()
            .stroke(isSelected ? Color.clear : ds.colors.inspectorFieldBorder, lineWidth: 1)
        )
        .contentShape(Capsule())
    }
    .buttonStyle(.plain)
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var selected: Set<String> = ["Color"]
    let options = ["All", "Color", "Black & White"]

    var body: some View {
      HStack(spacing: 6) {
        ForEach(options, id: \.self) { option in
          InspectorToggleChip(option, isSelected: selected.contains(option)) {
            if selected.contains(option) {
              selected.remove(option)
            } else {
              selected.insert(option)
            }
          }
        }
      }
      .padding()
    }
  }
  return PreviewContainer()
}
