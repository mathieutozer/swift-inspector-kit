#if canImport(AppKit)
  import AppKit
#endif
import DesignSystem
import SwiftUI

/// A color channel value shown in `ColorPanel`'s stepper row (e.g. R / G / B).
public struct ColorChannel: Identifiable, Sendable {
  public var id: String { label }
  public let label: String
  public let value: Int

  public init(_ label: String, _ value: Int) {
    self.label = label
    self.value = value
  }
}

/// The shared color-picking panel of the fill-editor popovers (Sketch master
/// `InspectorKit/ColorPanel`): saturation/brightness square, hue and alpha sliders,
/// color-model row, channel steppers, and hex + alpha fields. Fixed 248×288, render-only —
/// values come in as props, edits leave through closures.
///
/// Knob positions are normalized fractions of the slider travel (`0…1` over
/// `track width − knob size`), so a fraction of 1 pins the knob flush with the track end.
public struct ColorPanel: View {
  let hueColor: Color
  let sbKnobPosition: CGPoint
  let hueFraction: Double
  let alphaFraction: Double
  let alphaKnobColor: Color
  let colorModel: String
  let colorModelOptions: [String]
  let channels: [ColorChannel]
  let alphaValue: Int
  let hexString: String
  let onColorModelChange: (String) -> Void
  let onChannelChange: (String, Int) -> Void
  let onAlphaChange: (Int) -> Void
  let onHexChange: (String) -> Void
  let onNoColor: () -> Void
  let onAddSwatch: () -> Void
  let onSBChange: (Double, Double) -> Void
  let onHueChange: (Double) -> Void
  let onAlphaFractionChange: (Double) -> Void

  @Environment(\.design) var ds
  @State private var menuController = InspectorMenuController()
  @State private var hexText = ""
  @FocusState private var hexFocused: Bool

  public init(
    hueColor: Color,
    sbKnobPosition: CGPoint,
    hueFraction: Double,
    alphaFraction: Double,
    alphaKnobColor: Color = .white,
    colorModel: String = "RGBA",
    colorModelOptions: [String] = ["RGBA", "HSBA"],
    channels: [ColorChannel],
    alphaValue: Int,
    hexString: String,
    onColorModelChange: @escaping (String) -> Void = { _ in },
    onChannelChange: @escaping (String, Int) -> Void = { _, _ in },
    onAlphaChange: @escaping (Int) -> Void = { _ in },
    onHexChange: @escaping (String) -> Void = { _ in },
    onNoColor: @escaping () -> Void = {},
    onAddSwatch: @escaping () -> Void = {},
    onSBChange: @escaping (Double, Double) -> Void = { _, _ in },
    onHueChange: @escaping (Double) -> Void = { _ in },
    onAlphaFractionChange: @escaping (Double) -> Void = { _ in }
  ) {
    self.hueColor = hueColor
    self.sbKnobPosition = sbKnobPosition
    self.hueFraction = hueFraction
    self.alphaFraction = alphaFraction
    self.alphaKnobColor = alphaKnobColor
    self.colorModel = colorModel
    self.colorModelOptions = colorModelOptions
    self.channels = channels
    self.alphaValue = alphaValue
    self.hexString = hexString
    self.onColorModelChange = onColorModelChange
    self.onChannelChange = onChannelChange
    self.onAlphaChange = onAlphaChange
    self.onHexChange = onHexChange
    self.onNoColor = onNoColor
    self.onAddSwatch = onAddSwatch
    self.onSBChange = onSBChange
    self.onHueChange = onHueChange
    self.onAlphaFractionChange = onAlphaFractionChange
  }

  // Fixed geometry from the Sketch master (248×288, top-aligned).
  private enum Layout {
    static let width: CGFloat = 248
    static let height: CGFloat = 288
    static let sbHeight: CGFloat = 150
    static let barHeight: CGFloat = 10
    static let knobSize: CGFloat = 14
    static let hueTop: CGFloat = 10
    static let alphaTop: CGFloat = 8
    static let modelRowTop: CGFloat = 11.5
    static let modelRowHeight: CGFloat = 16
    static let steppersTop: CGFloat = 8.5
    static let fieldWidth: CGFloat = 78
    static let hexRowTop: CGFloat = 10
    static let hexPillSize = CGSize(width: 160, height: 24)
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      sbSquare
      hueSlider
        .padding(.top, Layout.hueTop)
      alphaSlider
        .padding(.top, Layout.alphaTop)
      modelRow
        .frame(height: Layout.modelRowHeight)
        .padding(.top, Layout.modelRowTop)
      channelRow
        .padding(.top, Layout.steppersTop)
      hexRow
        .padding(.top, Layout.hexRowTop)
      Spacer(minLength: 0)
    }
    .frame(width: Layout.width, height: Layout.height, alignment: .top)
  }

  // MARK: - Saturation/brightness square

  private var sbSquare: some View {
    // Two stacked gradients, as in the master: white→hue across, clear→black down.
    // Drawn with explicit sRGB lerps (`DeviceGradient`) — SwiftUI's own gradients blend
    // perceptually (Oklab), which visibly drifts from design-tool gradients.
    ZStack(alignment: .topLeading) {
      DeviceGradient(axis: .horizontal, stops: [(0, .white), (1, hueColor)])
      DeviceGradient(axis: .vertical, stops: [(0, .black.opacity(0)), (1, .black)])
      knob(fill: .clear, borderWidth: 3)
        .offset(
          x: sbKnobPosition.x * (Layout.width - Layout.knobSize),
          y: sbKnobPosition.y * (Layout.sbHeight - Layout.knobSize))
    }
    .frame(width: Layout.width, height: Layout.sbHeight)
    .clipShape(RoundedRectangle(cornerRadius: 8))
    .contentShape(Rectangle())
    .gesture(
      DragGesture(minimumDistance: 0)
        .onChanged { gesture in
          onSBChange(
            min(max(gesture.location.x / Layout.width, 0), 1),
            1 - min(max(gesture.location.y / Layout.sbHeight, 0), 1))
        }
    )
  }

  // MARK: - Sliders

  private var hueSlider: some View {
    slider(fraction: hueFraction, knobFill: hueColor, onChange: onHueChange) {
      DeviceGradient(
        axis: .horizontal,
        stops: [
          (0, Color(red: 1, green: 0, blue: 0)),
          (0.17, Color(red: 1, green: 1, blue: 0)),
          (0.33, Color(red: 0, green: 1, blue: 0)),
          (0.5, Color(red: 0, green: 1, blue: 1)),
          (0.67, Color(red: 0, green: 0, blue: 1)),
          (0.83, Color(red: 1, green: 0, blue: 1)),
          (1, Color(red: 1, green: 0, blue: 0)),
        ])
    }
  }

  private var alphaSlider: some View {
    slider(fraction: alphaFraction, knobFill: alphaKnobColor, onChange: onAlphaFractionChange) {
      AlphaCheckerBar()
    }
  }

  /// A 10pt track with a 14pt round knob overhanging 2pt above and below.
  private func slider<Track: View>(
    fraction: Double, knobFill: Color, onChange: @escaping (Double) -> Void,
    @ViewBuilder track: () -> Track
  ) -> some View {
    track()
      .frame(width: Layout.width, height: Layout.barHeight)
      .clipShape(RoundedRectangle(cornerRadius: 5))
      .overlay(alignment: .leading) {
        knob(fill: knobFill, borderWidth: 2.5)
          .offset(x: fraction * (Layout.width - Layout.knobSize))
      }
      .contentShape(Rectangle().inset(by: -3))
      .gesture(
        DragGesture(minimumDistance: 0)
          .onChanged { gesture in
            let travel = Layout.width - Layout.knobSize
            onChange(min(max((gesture.location.x - Layout.knobSize / 2) / travel, 0), 1))
          }
      )
  }

  private func knob(fill: Color, borderWidth: CGFloat) -> some View {
    Circle()
      .fill(fill)
      .overlay(Circle().strokeBorder(Color.white, lineWidth: borderWidth))
      .frame(width: Layout.knobSize, height: Layout.knobSize)
  }

  // MARK: - Color model row

  private var modelRow: some View {
    HStack(spacing: 0) {
      Button {
        menuController.present(options: colorModelOptions, selected: colorModel) { newValue in
          onColorModelChange(newValue)
        }
      } label: {
        HStack(spacing: 3) {
          Text(colorModel)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(ds.colors.textPrimary)
          Image(systemName: "chevron.up.chevron.down")
            .font(.system(size: 9, weight: .medium))
            .foregroundStyle(ds.colors.textSecondary)
        }
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .background(InspectorMenuAnchor(controller: menuController))
      Spacer(minLength: 0)
      HStack(spacing: 16) {
        Button(action: onNoColor) {
          Image(systemName: "circle.dashed")
            .font(.system(size: 13))
            .foregroundStyle(ds.colors.textSecondary)
            .frame(width: 16)
        }
        .buttonStyle(.plain)
        Button(action: onAddSwatch) {
          Image(systemName: "plus.circle")
            .font(.system(size: 13))
            .foregroundStyle(ds.colors.textSecondary)
            .frame(width: 16)
        }
        .buttonStyle(.plain)
      }
      .padding(.trailing, 4)
    }
  }

  // MARK: - Channel steppers

  private var channelRow: some View {
    HStack(spacing: 7) {
      ForEach(channels) { channel in
        DragStepperField(
          label: channel.label,
          value: Binding(
            get: { channel.value },
            set: { onChannelChange(channel.label, $0) }),
          range: 0...255
        )
        .frame(width: Layout.fieldWidth)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  // MARK: - Hex + alpha row

  private var hexRow: some View {
    HStack(spacing: 10) {
      HStack(spacing: 7) {
        Text("#")
          .font(.system(size: 11))
          .foregroundStyle(ds.colors.inspectorFieldLabel)
        TextField("", text: $hexText)
          .textFieldStyle(.plain)
          .font(.system(size: 12, weight: .medium))
          .foregroundStyle(ds.colors.textPrimary)
          .focused($hexFocused)
          .onSubmit { onHexChange(hexText) }
          .onChange(of: hexFocused) { _, focused in
            if !focused { onHexChange(hexText) }
          }
          .onChange(of: hexString) { _, newValue in
            // Typing only changes `hexText` (committed on submit/blur), so a `hexString`
            // prop change is always external — e.g. a knob drag — and must show even
            // while the field is focused.
            hexText = newValue
          }
          .onAppear { hexText = hexString }
      }
      .padding(.leading, 10)
      .frame(width: Layout.hexPillSize.width, height: Layout.hexPillSize.height)
      .background(
        RoundedRectangle(cornerRadius: 7)
          .fill(ds.colors.surface)
      )
      .overlay(
        RoundedRectangle(cornerRadius: 7)
          .strokeBorder(ds.colors.accent, lineWidth: 2)
      )
      DragStepperField(
        label: "A",
        value: Binding(get: { alphaValue }, set: { onAlphaChange($0) }),
        range: 0...100,
        suffix: "%"
      )
      .frame(width: Layout.fieldWidth)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

/// A linear gradient interpolated component-wise in sRGB ("device" lerp), matching how
/// design tools render gradients. SwiftUI's `LinearGradient` blends perceptually (Oklab)
/// and drifts visibly on saturated ramps (a magenta→red ramp passes through rose).
private struct DeviceGradient: View {
  enum Axis { case horizontal, vertical }
  let axis: Axis
  let stops: [(Double, Color)]

  var body: some View {
    Canvas { context, size in
      let resolved: [(Double, [CGFloat])] = stops.map { location, color in
        return (location, srgbComponents(color))
      }
      let length = axis == .horizontal ? size.width : size.height
      let step: CGFloat = 0.5
      var offset: CGFloat = 0
      while offset < length {
        let t = Double((offset + step / 2) / length)
        // Stops are ascending: lower = last stop at or before t, upper = first after.
        var lower = resolved[0]
        var upper = resolved[resolved.count - 1]
        for stop in resolved {
          if stop.0 <= t {
            lower = stop
          } else {
            upper = stop
            break
          }
        }
        let span = upper.0 - lower.0
        let f = span > 0 ? CGFloat((t - lower.0) / span) : 0
        let c = (0..<4).map { lower.1[$0] + (upper.1[$0] - lower.1[$0]) * f }
        let rect =
          axis == .horizontal
          ? CGRect(x: offset, y: 0, width: step, height: size.height)
          : CGRect(x: 0, y: offset, width: size.width, height: step)
        context.fill(
          Path(rect),
          with: .color(Color(red: c[0], green: c[1], blue: c[2]).opacity(c[3])))
        offset += step
      }
    }
  }
}

/// The alpha slider's transparency motif: 10×5 cells in two rows, alternating light grays.
private struct AlphaCheckerBar: View {
  var body: some View {
    Canvas { context, size in
      let cell = CGSize(width: 10, height: 5)
      let columns = Int(ceil(size.width / cell.width))
      for row in 0..<2 {
        for column in 0..<columns {
          let even = (row + column) % 2 == 0
          let rect = CGRect(
            x: CGFloat(column) * cell.width,
            y: CGFloat(row) * cell.height,
            width: cell.width,
            height: cell.height)
          context.fill(
            Path(rect),
            with: .color(
              even
                ? Color(red: 220 / 255, green: 220 / 255, blue: 220 / 255)
                : Color(red: 245 / 255, green: 245 / 255, blue: 245 / 255)))
        }
      }
    }
  }
}

#Preview {
  ColorPanel(
    hueColor: Color(red: 224 / 255, green: 32 / 255, blue: 32 / 255),
    sbKnobPosition: CGPoint(x: 2.0 / 234.0, y: 40.0 / 136.0),
    hueFraction: 0,
    alphaFraction: 1,
    alphaKnobColor: Color(white: 240 / 255),
    channels: [ColorChannel("R", 216), ColorChannel("G", 216), ColorChannel("B", 216)],
    alphaValue: 100,
    hexString: "D8D8D8"
  )
  .padding(20)
}
