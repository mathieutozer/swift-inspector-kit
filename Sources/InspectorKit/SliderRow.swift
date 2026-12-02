import DesignSystem
import SwiftUI

/// Slider with label and formatted value display.
public struct SliderRow: View {
  let label: String
  @Binding var value: Double
  let range: ClosedRange<Double>
  var format: String = "%.1f"
  @Environment(\.design) var ds

  public init(
    label: String,
    value: Binding<Double>,
    range: ClosedRange<Double>,
    format: String = "%.1f"
  ) {
    self.label = label
    self._value = value
    self.range = range
    self.format = format
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      HStack {
        Text(label)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
        Spacer()
        Text(String(format: format, value))
          .font(ds.typography.inspectorText)
          .monospacedDigit()
          .frame(minWidth: 40, alignment: .trailing)
      }
      Slider(value: $value, in: range)
        .controlSize(.small)
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var value = 0.75

    var body: some View {
      SliderRow(label: "Opacity", value: $value, range: 0...1, format: "%.2f")
        .padding()
        .frame(width: 240)
    }
  }
  return PreviewContainer()
}
