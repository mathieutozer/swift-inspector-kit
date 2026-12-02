import DesignSystem
import SwiftUI

/// Width/Height field pair using pill-shaped drag-stepper controls.
public struct DimensionFields: View {
  var widthLabel: String = "W"
  var heightLabel: String = "H"
  var widthBinding: Binding<String>
  var heightBinding: Binding<String>
  
  @Binding var isAspectRatioLocked: Bool
  @Binding var horizontalSizing: String
  @Binding var verticalSizing: String
  var onResizeToFit: (() -> Void)? = nil

  @Environment(\.design) var ds

  public init(
    widthLabel: String = "W",
    heightLabel: String = "H",
    widthBinding: Binding<String>,
    heightBinding: Binding<String>,
    isAspectRatioLocked: Binding<Bool> = .constant(false),
    horizontalSizing: Binding<String> = .constant("Fixed"),
    verticalSizing: Binding<String> = .constant("Fixed"),
    onResizeToFit: (() -> Void)? = nil
  ) {
    self.widthLabel = widthLabel
    self.heightLabel = heightLabel
    self.widthBinding = widthBinding
    self.heightBinding = heightBinding
    self._isAspectRatioLocked = isAspectRatioLocked
    self._horizontalSizing = horizontalSizing
    self._verticalSizing = verticalSizing
    self.onResizeToFit = onResizeToFit
  }

  public var body: some View {
    VStack(spacing: ds.spacing.sm) {
      InspectorRow {
        let wValBinding = Binding<Int>(
          get: { Int(widthBinding.wrappedValue) ?? 1 },
          set: { newValue in
            let oldW = Int(widthBinding.wrappedValue) ?? 1
            let oldH = Int(heightBinding.wrappedValue) ?? 1
            widthBinding.wrappedValue = String(newValue)
            if isAspectRatioLocked && oldW > 0 {
              let ratio = Double(oldH) / Double(oldW)
              let newH = Int(round(Double(newValue) * ratio))
              heightBinding.wrappedValue = String(newH)
            }
          }
        )

        let hValBinding = Binding<Int>(
          get: { Int(heightBinding.wrappedValue) ?? 1 },
          set: { newValue in
            let oldW = Int(widthBinding.wrappedValue) ?? 1
            let oldH = Int(heightBinding.wrappedValue) ?? 1
            heightBinding.wrappedValue = String(newValue)
            if isAspectRatioLocked && oldH > 0 {
              let ratio = Double(oldW) / Double(oldH)
              let newW = Int(round(Double(newValue) * ratio))
              widthBinding.wrappedValue = String(newW)
            }
          }
        )

        DragStepperField(label: widthLabel, value: wValBinding)
          .frame(width: 80)
        DragStepperField(label: heightLabel, value: hValBinding)
          .frame(width: 80)
        // Lock aspect ratio button
        Button {
          isAspectRatioLocked.toggle()
        } label: {
          Image(systemName: isAspectRatioLocked ? "lock.fill" : "lock.open.fill")
            .font(ds.typography.inspectorSmall(10))
            .frame(width: 14, height: 14)
        }
        .buttonStyle(.plain)
        .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
        .padding(.horizontal, ds.spacing.inspectorFieldVerticalPadding + 2)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .fill(isAspectRatioLocked ? ds.colors.accent : ds.colors.inspectorFieldBackground)
        )
        .foregroundStyle(isAspectRatioLocked ? Color.white : ds.colors.textSecondary)
        .overlay(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .strokeBorder(isAspectRatioLocked ? ds.colors.accent : Color.clear, lineWidth: 0.0)
        )

        // Resize to fit button
        Button {
          onResizeToFit?()
        } label: {
          Image(systemName: "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left")
            .font(ds.typography.inspectorSmall(10))
            .frame(width: 14, height: 14)
        }
        .buttonStyle(.plain)
        .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
        .padding(.horizontal, ds.spacing.inspectorFieldVerticalPadding + 2)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .fill(ds.colors.inspectorFieldBackground)
        )
        .foregroundStyle(ds.colors.textSecondary)
        .overlay(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .strokeBorder(Color.clear, lineWidth: 0.0)
        )
      }

      /* Disabled for now
      // Horizontal and vertical sizing dropdowns
      HStack(spacing: ds.spacing.sm) {
        InspectorDropdown(
          icon: nil,
          selection: $horizontalSizing,
          options: ["Fixed", "Hug", "Fill"]
        )
        InspectorDropdown(
          icon: nil,
          selection: $verticalSizing,
          options: ["Fixed", "Hug", "Fill"]
        )
      }
       */
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var w = "1552"
    @State private var h = "1012"
    @State private var locked = true
    @State private var hSizing = "Fixed"
    @State private var vSizing = "Fixed"

    var body: some View {
      DimensionFields(
        widthBinding: $w,
        heightBinding: $h,
        isAspectRatioLocked: $locked,
        horizontalSizing: $hSizing,
        verticalSizing: $vSizing
      )
      .padding()
      .frame(width: 320)
    }
  }
  return PreviewContainer()
}
