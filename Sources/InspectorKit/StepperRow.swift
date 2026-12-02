import DesignSystem
import SwiftUI

/// Stepper with label (text or custom icon/view), editable drag-to-scrub field, and stepper arrows.
public struct StepperRow: View {
  private let labelContent: AnyView?
  @Binding var value: Int
  let range: ClosedRange<Int>
  var step: Int = 1
  @Environment(\.design) var ds

  public init(
    label: String,
    value: Binding<Int>,
    range: ClosedRange<Int>,
    step: Int = 1
  ) {
    self.labelContent = AnyView(Text(label))
    self._value = value
    self.range = range
    self.step = step
  }

  public init<L: View>(
    value: Binding<Int>,
    range: ClosedRange<Int>,
    step: Int = 1,
    @ViewBuilder label: () -> L
  ) {
    self.labelContent = AnyView(label())
    self._value = value
    self.range = range
    self.step = step
  }

  public var body: some View {
    HStack(spacing: ds.spacing.xs) {
      if let labelContent = labelContent {
        labelContent
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
      }
      Spacer()
      // Single pill that contains the value + chromeless chevrons inside (no extra chrome)
      DragStepperField(label: "", value: $value, range: range, step: step, showStepper: true)
        .frame(width: 76)
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var value = 12
    @State private var valueWithIcon = 5

    var body: some View {
      VStack(spacing: 8) {
        StepperRow(label: "Corner Radius", value: $value, range: 0...64, step: 2)
        StepperRow(value: $valueWithIcon, range: 1...10) {
          Image(systemName: "number.square.fill")
        }
      }
      .padding()
      .frame(width: 240)
    }
  }
  return PreviewContainer()
}
