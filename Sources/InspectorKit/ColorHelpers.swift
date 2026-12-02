#if canImport(AppKit)
  import AppKit
#endif
#if canImport(UIKit)
  import UIKit
#endif
import SwiftUI

/// Parse a hex color string (e.g. "#FF8800" or "FF8800") into a SwiftUI Color.
public func colorFromHex(_ hex: String) -> Color {
  var h = hex.trimmingCharacters(in: .whitespacesAndNewlines)
  if h.hasPrefix("#") { h.removeFirst() }
  guard h.count == 6, let value = UInt64(h, radix: 16) else { return .clear }
  let r = Double((value >> 16) & 0xFF) / 255.0
  let g = Double((value >> 8) & 0xFF) / 255.0
  let b = Double(value & 0xFF) / 255.0
  return Color(red: r, green: g, blue: b)
}

/// Convert a SwiftUI Color to a Hex color string (e.g. "FF8800").
public func hexFromColor(_ color: Color) -> String {
  #if os(macOS)
    let nsColor = NSColor(color).usingColorSpace(.deviceRGB) ?? NSColor(color)
    let r = Int(round(nsColor.redComponent * 255))
    let g = Int(round(nsColor.greenComponent * 255))
    let b = Int(round(nsColor.blueComponent * 255))
  #else
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0
    var alpha: CGFloat = 0
    UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    let r = Int(round(red * 255))
    let g = Int(round(green * 255))
    let b = Int(round(blue * 255))
  #endif
  return String(format: "%02X%02X%02X", r, g, b)
}

/// The color's red/green/blue/alpha components in the sRGB space.
///
/// Used where a gradient or swatch has to be interpolated component-wise rather than
/// handed to SwiftUI (which blends perceptually), so it needs concrete numbers.
func srgbComponents(_ color: Color) -> [CGFloat] {
  #if os(macOS)
    let ns = NSColor(color).usingColorSpace(.sRGB) ?? .black
    return [ns.redComponent, ns.greenComponent, ns.blueComponent, ns.alphaComponent]
  #else
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0
    var alpha: CGFloat = 0
    UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [red, green, blue, alpha]
  #endif
}
