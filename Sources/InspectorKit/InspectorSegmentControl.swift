import DesignSystem
import SwiftUI

// For use at the top of inspectors
public struct InspectorSegmentedContainer<Content: View>: View {
  var content: Content
  @Environment(\.design) var ds
  public init(content: Content) {
    self.content = content
  }
  
  public var body: some View {
    content
      .frame(height: InspectorMetrics.isTouch ? 40 : 30)
      .padding(.horizontal, InspectorMetrics.isTouch ? 16 : ds.spacing.sm)
      .padding(.top, InspectorMetrics.isTouch ? 8 : 0)
      .padding(.bottom, InspectorMetrics.isTouch ? 4 : ds.spacing.xs)
  }
}


/// A custom segmented control matching the Figma/Sketch style of reference screenshots.
/// Displays options side-by-side in a pill, with the selected item highlighted in the accent color.
public struct InspectorSegmentControl<T: Hashable, Content: View>: View {
  @Binding var selection: T
  let options: [T]
  let content: (T) -> Content

  @Environment(\.design) var ds
  @Environment(\.inspectorStyle) private var style

  public init(
    selection: Binding<T>,
    options: [T],
    @ViewBuilder content: @escaping (T) -> Content
  ) {
    self._selection = selection
    self.options = options
    self.content = content
  }

  public var body: some View {
    Group {
      if style.isFluid && !InspectorMetrics.isTouch {
        InspectorFluidSegments(
          selection: selection, options: options, onSelect: { selection = $0 }
        ) { option, _ in content(option) }
      } else {
        classic
      }
    }
    // On the Mac at least `inspectorControlHeight`, the height of the dropdowns, picker
    // pills and stepper fields in the rows around it (FB-1603: it hugged its labels and
    // drew shorter). A host that frames it taller (a tab bar) still gets its own height.
    .frame(minHeight: InspectorMetrics.isTouch ? nil : ds.spacing.inspectorControlHeight)
  }

  private var classic: some View {
    HStack(spacing: 2) {
      ForEach(options, id: \.self) { option in
        let isSelected = selection == option
        Button {
          selection = option
        } label: {
          content(option)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(segmentBackground(isSelected: isSelected))
        .foregroundStyle(segmentForeground(isSelected: isSelected))
      }
    }
    .padding(2)
    .background(
      Capsule()
        .fill(
          InspectorMetrics.isTouch
            ? ds.colors.inspectorTouchFill : ds.colors.inspectorFieldBackground)
    )
    .overlay(
      RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
        .strokeBorder(Color.clear, lineWidth: 0.0)
    )
  }

  /// The Mac's selected segment is accent-filled; on touch it's a white capsule on the tertiary
  /// fill, as iOS's segmented controls (board c7vYf, iPad Inspector / Tab Bar).
  @ViewBuilder private func segmentBackground(isSelected: Bool) -> some View {
    if InspectorMetrics.isTouch {
      Capsule()
        .fill(isSelected ? ds.colors.inspectorCardBackground : Color.clear)
        .shadow(color: .black.opacity(isSelected ? 0.08 : 0), radius: 4, y: 1)
    } else {
      Capsule()
        .fill(isSelected ? ds.colors.accent : Color.clear)
    }
  }

  private func segmentForeground(isSelected: Bool) -> Color {
    if InspectorMetrics.isTouch { return ds.colors.textPrimary }
    return isSelected ? Color.white : ds.colors.textSecondary
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var align = "Left"

    var body: some View {
      InspectorSegmentControl(
        selection: $align,
        options: ["Left", "Center", "Right"]
      ) { option in
        Text(option)
          .font(.system(size: 10, weight: .medium))
      }
      .frame(width: 240, height: 30)
      .padding()
    }
  }
  return PreviewContainer()
}
