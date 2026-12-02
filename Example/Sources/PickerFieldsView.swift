import AppKit
import InspectorKit
import SwiftUI

/// Picker fields for each kind of grid cell: click a field and its search lands over
/// it — type to filter, arrows to move, Return to pick.
struct PickerFieldsView: View {
  @State private var backdrop: String? = "forest_floor"
  @State private var prop = "backpack"
  @State private var eyeColour: String? = "Green"
  @State private var timeOfDay = "Noon"
  @State private var weather: String? = nil
  @State private var customCount = 0

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      InspectorSection("Image Cells") {
        InspectorPickerField(
          "Backdrop",
          selection: $backdrop,
          items: Self.backdrops,
          searchPrompt: "Search backdrops",
          categories: ["Outdoor", "Prop"],
          allowsNone: true)
        InspectorPickerField(
          "Prop",
          selection: $prop,
          items: Self.props,
          searchPrompt: "Search props")
      }
      InspectorSection("Swatch Cells") {
        InspectorPickerField(
          "Eye colour",
          selection: $eyeColour,
          items: Self.eyeColours,
          searchPrompt: "Search colours",
          allowsNone: true,
          onCustom: { customCount += 1 })
        if customCount > 0 {
          Text("Custom… pressed \(customCount)×")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }
      InspectorSection("Icon Cells") {
        InspectorPickerField(
          "Time of day",
          selection: $timeOfDay,
          items: Self.timesOfDay,
          searchPrompt: "Search times")
        InspectorPickerField(
          "Weather",
          selection: $weather,
          items: Self.weathers,
          placeholder: "Clear",
          searchPrompt: "Search weather",
          allowsNone: true)
      }
    }
  }

  // MARK: - Fixtures

  private static func image(_ name: String) -> InspectorPickerVisual {
    .image(NSImage(named: name))
  }

  static let backdrops: [InspectorPickerItem<String>] = [
    ("forest_floor", "Forest floor", "Outdoor"),
    ("cave_entrance", "Cave entrance", "Outdoor"),
    ("mountain_pass", "Mountain pass", "Outdoor"),
    ("mannequin_base", "Mannequin", "Prop"),
    ("backpack", "Backpack", "Prop"),
    ("sword", "Sword", "Prop"),
    ("sunglasses", "Sunglasses", "Prop"),
    ("baseball_cap", "Baseball cap", "Prop"),
  ].map { InspectorPickerItem(id: $0.0, title: $0.1, visual: image($0.0), category: $0.2) }

  static let props: [InspectorPickerItem<String>] = [
    ("backpack", "Backpack"), ("sword", "Sword"), ("sunglasses", "Sunglasses"),
    ("baseball_cap", "Baseball cap"),
  ].map { InspectorPickerItem(id: $0.0, title: $0.1, visual: image($0.0), keywords: ["gear"]) }

  private static func swatch(_ hex: Int) -> InspectorPickerVisual {
    let red = Double((hex >> 16) & 0xFF) / 255
    let green = Double((hex >> 8) & 0xFF) / 255
    let blue = Double(hex & 0xFF) / 255
    return .swatch(Color(red: red, green: green, blue: blue))
  }

  static let eyeColours: [InspectorPickerItem<String>] = [
    ("Dark brown", 0x3B2416), ("Brown", 0x6B4226), ("Amber", 0xB5782B), ("Hazel", 0x8E7A3B),
    ("Green", 0x4E7A4C), ("Grey", 0x8E959C), ("Blue", 0x4D7FB3), ("Light blue", 0x8DB4D6),
    ("Violet", 0x6E5A99), ("Black", 0x1C1A19), ("Grey-green", 0x7C8C79),
    ("Heterochromia", 0x4D7FB3),
  ].map { (name: String, hex: Int) in
    InspectorPickerItem(id: name, title: name, visual: swatch(hex))
  }

  static let timesOfDay: [InspectorPickerItem<String>] = [
    ("Dawn", "sunrise"), ("Morning", "sun.min"), ("Noon", "sun.max"),
    ("Golden hour", "sun.haze"), ("Dusk", "sunset"), ("Blue hour", "moon.haze"),
    ("Night", "moon.stars"),
  ].map { InspectorPickerItem(id: $0.0, title: $0.0, visual: .icon($0.1)) }

  static let weathers: [InspectorPickerItem<String>] = [
    ("Overcast", "cloud", ["grey"]), ("Rain", "cloud.rain", ["wet", "storm"]),
    ("Storm", "cloud.bolt.rain", ["thunder", "lightning"]), ("Snow", "cloud.snow", ["cold"]),
    ("Fog", "cloud.fog", ["mist", "haze"]), ("Wind", "wind", ["breeze"]),
  ].map { InspectorPickerItem(id: $0.0, title: $0.0, visual: .icon($0.1), keywords: $0.2) }
}
