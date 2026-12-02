import DesignSystem
import SwiftUI

/// The three fill kinds a fill-editor popover can switch between.
public enum FillEditorMode: String, CaseIterable, Sendable {
  case color
  case gradient
  case image

  /// SF Symbol shown in the mode picker segment.
  var symbolName: String {
    switch self {
    case .color: return "circle"
    case .gradient: return "line.3.horizontal"
    case .image: return "photo.circle"
    }
  }
}

/// The icon-only mode picker at the top of the fill-editor popover: three fixed-size
/// segments (color / gradient / image) in a pill, the selected one highlighted with an
/// accent capsule — the same treatment as the selected state in `InspectorSegmentControl`,
/// sized for the popover header. Shared by all `FillEditor` variants.
public struct FillModePicker: View {
  let selection: FillEditorMode
  let onChange: (FillEditorMode) -> Void

  @Environment(\.design) var ds

  public init(selection: FillEditorMode, onChange: @escaping (FillEditorMode) -> Void) {
    self.selection = selection
    self.onChange = onChange
  }

  public var body: some View {
    HStack(spacing: 2) {
      ForEach(FillEditorMode.allCases, id: \.self) { mode in
        let isSelected = selection == mode
        Button {
          onChange(mode)
        } label: {
          Image(systemName: mode.symbolName)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(isSelected ? Color.white : ds.colors.textSecondary)
            .frame(width: 44, height: 22)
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
  FillModePicker(selection: .image, onChange: { _ in })
    .padding()
}
