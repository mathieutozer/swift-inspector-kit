import InspectorKit
import SwiftUI

struct ColorHelpersView: View {
  @State private var isFillOn = true
  @State private var fillColor = Color(red: 0.29, green: 0.38, blue: 0.70) // #4A60B2
  @State private var fillOpacity = 100
  @State private var isFillSelected = true
  @State private var showsFillEditor = false

  @State private var layerStyle = "No Layer Style"
  @State private var blendMode = "Normal"
  @State private var layerOpacity = 100

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      InspectorSection("Fills", headerActions: {
        Button {
          // Plus button simulation
        } label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        ColorFillRow(
          isOn: $isFillOn,
          color: $fillColor,
          opacity: $fillOpacity,
          isSelected: $isFillSelected,
          onWellTap: { showsFillEditor = true }
        )
        .fillEditorPopover(
          isPresented: $showsFillEditor, color: $fillColor, opacity: $fillOpacity)

        VStack(alignment: .leading, spacing: 4) {
          InspectorRow(label: "Fill Status", value: isFillOn ? "Enabled" : "Disabled")
          InspectorRow(label: "Hex Code", value: "#\(hexFromColor(fillColor))")
          InspectorRow(label: "Fill Opacity", value: "\(fillOpacity)%")
        }
      }

      InspectorSection("Style", headerActions: {
        Button {
          // Plus button simulation
        } label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        LayerStyleRow(styleName: layerStyle) {
          layerStyle = layerStyle == "No Layer Style" ? "Primary Button Style" : "No Layer Style"
        }

        BlendModeOpacityRow(blendMode: $blendMode, opacity: $layerOpacity)

        VStack(alignment: .leading, spacing: 4) {
          InspectorRow(label: "Active Style", value: layerStyle)
          InspectorRow(label: "Blend Mode", value: blendMode)
          InspectorRow(label: "Layer Opacity", value: "\(layerOpacity)%")
        }
      }
    }
  }
}

#Preview {
  ScrollView {
    ColorHelpersView()
      .padding(20)
  }
  .frame(width: 320, height: 500)
}

