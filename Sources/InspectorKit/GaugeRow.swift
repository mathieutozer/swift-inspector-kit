import DesignSystem
import SwiftUI

/// A premium interactive Gauge control row.
/// Renders value fills on a linear capacity bar, allowing direct drag/click updates.
public struct GaugeRow: View {
  let label: String
  @Binding var value: Double
  let range: ClosedRange<Double>
  var format: String = "%.1f"
  let isInline: Bool
  @Environment(\.design) var ds

  @State private var isDragging = false
  @State private var initialValue: Double = 0.0

  public init(
    label: String,
    value: Binding<Double>,
    range: ClosedRange<Double>,
    format: String = "%.1f",
    isInline: Bool = false
  ) {
    self.label = label
    self._value = value
    self.range = range
    self.format = format
    self.isInline = isInline
  }

  /// Convenience initializer for inline usage inside custom layouts.
  public init(
    value: Binding<Double>,
    range: ClosedRange<Double>,
    format: String = "%.1f",
    isInline: Bool = true
  ) {
    self.label = ""
    self._value = value
    self.range = range
    self.format = format
    self.isInline = isInline
  }

  public var body: some View {
    if isInline {
      Gauge(value: value, in: range) {
        Text("")
      } currentValueLabel: {
        Text(String(format: format, value))
          .foregroundStyle(ds.colors.textPrimary)
      } minimumValueLabel: {
        Text(String(format: "%.1f", range.lowerBound))
          .foregroundStyle(ds.colors.textTertiary)
      } maximumValueLabel: {
        Text(String(format: "%.1f", range.upperBound))
          .foregroundStyle(ds.colors.textTertiary)
      }
      .gaugeStyle(.accessoryCircular)
      .tint(ds.colors.accent)
      .scaleEffect(0.35)
      .frame(width: 24, height: 24)
      .contentShape(Rectangle())
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { gesture in
            if !isDragging {
              isDragging = true
              initialValue = value
            }
            let rangeSpan = range.upperBound - range.lowerBound
            // 100 pixels of horizontal drag sweeps the full range
            let delta = (gesture.translation.width / 100.0) * rangeSpan
            let val = max(range.lowerBound, min(initialValue + delta, range.upperBound))
            value = val
          }
          .onEnded { _ in
            isDragging = false
          }
      )
    } else {
      HStack(alignment: .center, spacing: ds.spacing.sm) {
        Text(label)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
        
        Spacer()
        
        Gauge(value: value, in: range) {
          Text("")
        } currentValueLabel: {
          Text(String(format: format, value))
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(ds.colors.textPrimary)
        } minimumValueLabel: {
          Text(String(format: "%.1f", range.lowerBound))
            .font(.system(size: 8))
            .foregroundStyle(ds.colors.textTertiary)
        } maximumValueLabel: {
          Text(String(format: "%.1f", range.upperBound))
            .font(.system(size: 8))
            .foregroundStyle(ds.colors.textTertiary)
        }
        .gaugeStyle(.accessoryCircular)
        .tint(ds.colors.accent)
        .scaleEffect(0.35)
        .frame(width: 24, height: 24)
        .contentShape(Rectangle())
        .gesture(
          DragGesture(minimumDistance: 0)
            .onChanged { gesture in
              if !isDragging {
                isDragging = true
                initialValue = value
              }
              let rangeSpan = range.upperBound - range.lowerBound
              // 100 pixels of horizontal drag sweeps the full range
              let delta = (gesture.translation.width / 100.0) * rangeSpan
              let val = max(range.lowerBound, min(initialValue + delta, range.upperBound))
              value = val
            }
            .onEnded { _ in
              isDragging = false
            }
        )
      }
      .padding(.vertical, 4)
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var value = 1.0

    var body: some View {
      InspectorRow {
        GaugeRow(label: "Strength", value: $value, range: 0.1...3.0)
      }
      .frame(width: 240)
    }
  }
  return PreviewContainer()
}
