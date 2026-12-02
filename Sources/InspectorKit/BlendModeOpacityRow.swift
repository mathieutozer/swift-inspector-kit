import DesignSystem
import SwiftUI

/// A row showing a blend mode picker and an opacity stepper matching shot2.png.
public struct BlendModeOpacityRow: View {
  @Binding var blendMode: String
  @Binding var opacity: Int
  
  let blendModes: [String] = ["Normal", "Multiply", "Screen", "Overlay", "Darken", "Lighten"]
  
  @Environment(\.design) var ds

  public init(blendMode: Binding<String>, opacity: Binding<Int>) {
    self._blendMode = blendMode
    self._opacity = opacity
  }

  public var body: some View {
    HStack(spacing: ds.spacing.sm) {
      InspectorDropdown(
        icon: "droplet",
        selection: $blendMode,
        options: blendModes
      )
      
      DragStepperField(value: $opacity, range: 0...100, suffix: "%") {
        CheckerboardIcon()
      }
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var blendMode = "Normal"
    @State private var opacity = 100

    var body: some View {
      BlendModeOpacityRow(
        blendMode: $blendMode,
        opacity: $opacity
      )
      .padding()
      .frame(width: 320)
    }
  }
  return PreviewContainer()
}
