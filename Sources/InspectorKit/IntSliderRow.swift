import DesignSystem
import SwiftUI

/// Int-backed slider for pixel art cleanup and similar uses.
public struct IntSliderRow: View {
  let label: String
  let value: Int
  let range: ClosedRange<Int>
  let onChange: (Int) -> Void
  @Environment(\.design) var ds

  public init(
    label: String,
    value: Int,
    range: ClosedRange<Int>,
    onChange: @escaping (Int) -> Void
  ) {
    self.label = label
    self.value = value
    self.range = range
    self.onChange = onChange
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: ds.spacing.xs) {
      HStack {
        Text(label)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
        Spacer()
        Text("\(value)")
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
          .monospacedDigit()
      }

      Slider(
        value: Binding(
          get: { Double(value) },
          set: { onChange(Int($0)) }
        ),
        in: Double(range.lowerBound)...Double(range.upperBound),
        step: 1.0
      )
      .controlSize(.small)
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var radius = 8

    var body: some View {
      IntSliderRow(label: "Blur Radius", value: radius, range: 0...40) {
        radius = $0
      }
      .padding()
      .frame(width: 240)
    }
  }
  return PreviewContainer()
}
