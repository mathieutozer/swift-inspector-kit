import AppKit
import DesignSystem
import InspectorKit
import SwiftUI

/// Demo wiring for the fill-editor popovers: the content shown when a `ColorFillRow`
/// round well is tapped (via `onWellTap`). Opens in Color mode — it's a color well —
/// and the header's `FillModePicker` switches between the Color, Gradient, and Image
/// editors. Edits reflect back into the host view's fill: the color panel drives the
/// well's color and opacity, and (in Image mode) picking a solid thumbnail recolors it.
struct FillEditorDemo: View {
  @Binding var color: Color
  @Binding var opacity: Int
  let onClose: () -> Void

  @State private var mode: FillEditorMode = .color
  @State private var hue: Double = 0
  @State private var fillMode = "Fill"
  @State private var blendMode = "Normal"
  @State private var libraryName = "Global Images"
  @State private var gradientType = "Linear · Classic"
  @State private var stops = FillEditorGradientFixtures.stops()
  @State private var selectedThumbIndex: Int? = 0

  @Environment(\.design) private var ds

  /// Swatch colors matching `FillEditorImageFixtures.thumbnails()` (index 0 is the
  /// checkerboard placeholder — selecting it leaves the color untouched).
  private static let thumbColors: [Color?] = [
    nil,
    Color(red: 74 / 255, green: 74 / 255, blue: 76 / 255),
    Color(red: 200 / 255, green: 200 / 255, blue: 202 / 255),
    Color(red: 48 / 255, green: 48 / 255, blue: 50 / 255),
    Color(red: 216 / 255, green: 207 / 255, blue: 210 / 255),
  ]

  var body: some View {
    Group {
      switch mode {
      case .color:
        FillEditorColor(
          blendMode: blendMode,
          panel: panel,
          onModeChange: { mode = $0 },
          onClose: onClose,
          onBlendModeChange: { blendMode = $0 }
        )
      case .gradient:
        FillEditorGradient(
          gradientType: gradientType,
          stops: stops,
          blendMode: blendMode,
          opacity: opacity,
          panel: panel,
          onModeChange: { mode = $0 },
          onClose: onClose,
          onGradientTypeChange: { gradientType = $0 },
          onStopSelect: { id in
            stops = stops.map {
              FillGradientStop(
                id: $0.id, fraction: $0.fraction, color: $0.color, isSelected: $0.id == id)
            }
          },
          onBlendModeChange: { blendMode = $0 },
          onOpacityChange: { opacity = $0 }
        )
      case .image:
        FillEditorImage(
          fillMode: fillMode,
          blendMode: blendMode,
          opacity: opacity,
          libraryName: libraryName,
          thumbnails: FillEditorImageFixtures.thumbnails(),
          selectedThumbIndex: selectedThumbIndex,
          onModeChange: { mode = $0 },
          onClose: onClose,
          onFillModeChange: { fillMode = $0 },
          onBlendModeChange: { blendMode = $0 },
          onOpacityChange: { opacity = $0 },
          onLibraryChange: { libraryName = $0 },
          onThumbSelect: { index in
            selectedThumbIndex = index
            if let swatch = Self.thumbColors[index] {
              color = swatch
            }
          }
        )
      }
    }
    // Melt the NSPopover chrome into the card's surface so the popover reads as the
    // design's floating card (the popover supplies the drop shadow).
    .presentationBackground(ds.colors.surface)
    .onAppear {
      hue = Double((NSColor(color).usingColorSpace(.sRGB) ?? .gray).hueComponent)
    }
  }

  /// A `ColorPanel` derived live from the well's color, so panel edits and the well
  /// round-trip: knob drags, channel/hex/alpha changes all update the bindings, which
  /// re-derive the knob positions. The hue lives in demo state so dragging the SB square
  /// on a gray color doesn't snap the hue slider back to red.
  private var panel: ColorPanel {
    let ns = (NSColor(color).usingColorSpace(.sRGB) ?? .gray)
    let channels = [
      ColorChannel("R", Int(round(ns.redComponent * 255))),
      ColorChannel("G", Int(round(ns.greenComponent * 255))),
      ColorChannel("B", Int(round(ns.blueComponent * 255))),
    ]
    return ColorPanel(
      hueColor: Color(hue: hue, saturation: 1, brightness: 1),
      sbKnobPosition: CGPoint(x: ns.saturationComponent, y: 1 - ns.brightnessComponent),
      hueFraction: hue,
      alphaFraction: Double(opacity) / 100,
      channels: channels,
      alphaValue: opacity,
      hexString: hexFromColor(color),
      onChannelChange: { label, value in
        var rgb = [ns.redComponent, ns.greenComponent, ns.blueComponent]
        let index = ["R": 0, "G": 1, "B": 2][label] ?? 0
        rgb[index] = CGFloat(value) / 255
        color = Color(red: rgb[0], green: rgb[1], blue: rgb[2])
      },
      onAlphaChange: { opacity = $0 },
      onHexChange: { hex in
        let parsed = colorFromHex(hex)
        if parsed != .clear { color = parsed }
      },
      onSBChange: { saturation, brightness in
        color = Color(hue: hue, saturation: saturation, brightness: brightness)
      },
      onHueChange: { fraction in
        hue = fraction
        color = Color(
          hue: fraction,
          saturation: ns.saturationComponent,
          brightness: ns.brightnessComponent)
      },
      onAlphaFractionChange: { opacity = Int(round($0 * 100)) }
    )
  }
}

extension View {
  /// Presents the fill-editor demo in a popover off the leading edge of a fill row's
  /// round well (the well sits just after the 20pt toggle in `ColorFillRow`).
  func fillEditorPopover(
    isPresented: Binding<Bool>,
    color: Binding<Color>,
    opacity: Binding<Int>
  ) -> some View {
    popover(
      isPresented: isPresented,
      attachmentAnchor: .rect(.rect(CGRect(x: 26, y: 0, width: 20, height: 22))),
      arrowEdge: .leading
    ) {
      FillEditorDemo(color: color, opacity: opacity) {
        isPresented.wrappedValue = false
      }
    }
  }
}
