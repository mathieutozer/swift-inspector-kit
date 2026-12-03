import DesignSystem
import SwiftUI

/// Equal-width text segments in a pill with an accent capsule on the selected one —
/// the text-labeled sibling of `FillModePicker` (Sketch master
/// `InspectorSegmentControl — Duo Left`). Used by the fill-editor popovers for the
/// Custom / Variables source switch.
public struct InspectorDuoSegmentControl: View {
  let selection: String
  let options: [String]
  let onChange: (String) -> Void

  @Environment(\.design) var ds
  @Environment(\.inspectorStyle) private var style

  public init(selection: String, options: [String], onChange: @escaping (String) -> Void) {
    self.selection = selection
    self.options = options
    self.onChange = onChange
  }

  public var body: some View {
    if style.isFluid {
      InspectorFluidSegments(
        selection: selection, options: options, height: ds.spacing.inspectorControlHeight,
        onSelect: onChange
      ) { option, isSelected in
        Text(option)
          .font(ds.typography.inspectorSmall(11, weight: isSelected ? .medium : .regular))
      }
    } else {
      classic
    }
  }

  private var classic: some View {
    HStack(spacing: 0) {
      ForEach(options, id: \.self) { option in
        let isSelected = selection == option
        Button {
          onChange(option)
        } label: {
          Text(option)
            .font(ds.typography.inspectorSmall(11, weight: isSelected ? .medium : .regular))
            .foregroundStyle(isSelected ? Color.white : ds.colors.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: ds.spacing.inspectorControlHeight)
            // A plain button only takes clicks on what it draws: without this, only the
            // label's glyphs are clickable, not the rest of the segment.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorModePickerCornerRadius - 1)
            .fill(isSelected ? ds.colors.accent : Color.clear)
        )
      }
    }
    .padding(2)
    .background(
      RoundedRectangle(cornerRadius: ds.radius.inspectorModePickerCornerRadius)
        .fill(ds.colors.inspectorFieldBackground)
    )
  }
}

#Preview {
  InspectorDuoSegmentControl(
    selection: "Custom", options: ["Custom", "Variables"], onChange: { _ in }
  )
  .frame(width: 248)
  .padding()
}
