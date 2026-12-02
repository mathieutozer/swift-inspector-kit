import InspectorKit
import SwiftUI

struct GeometryView: View {
  @State private var x = 120
  @State private var y = 80
  @State private var x2 = 0
  @State private var y2 = 0
  @State private var width = "1552"
  @State private var height = "1012"
  @State private var isLocked = true
  @State private var hSizing = "Fixed"
  @State private var vSizing = "Fixed"
  @State private var rotation = 0
  @State private var isFlippedH = false
  @State private var isFlippedV = false

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      InspectorSection("Layout & Dimensions") {
        DimensionFields(
          widthBinding: $width,
          heightBinding: $height,
          isAspectRatioLocked: $isLocked,
          horizontalSizing: $hSizing,
          verticalSizing: $vSizing
        ) {
          // Action for resize to fit
          width = "800"
          height = "600"
        }
        
        VStack(alignment: .leading, spacing: 4) {
          InspectorRow(label: "Sizing Modes", value: "\(hSizing) × \(vSizing)")
          InspectorRow(label: "Locked Ratio", value: isLocked ? "Yes" : "No")
        }
      }

      InspectorSection("Transform", headerActions: {
        Button {
          x = 0
          y = 0
          rotation = 0
          isFlippedH = false
          isFlippedV = false
        } label: {
          Image(systemName: "arrow.counterclockwise")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        TransformFields(
          x: $x,
          y: $y,
          rotation: $rotation,
          isFlippedHorizontal: $isFlippedH,
          isFlippedVertical: $isFlippedV
        )
        
        VStack(alignment: .leading, spacing: 4) {
          InspectorRow(label: "Position", value: "(\(x), \(y))")
          InspectorRow(label: "Rotation", value: "\(rotation)°")
          InspectorRow(label: "Flipped H/V", value: "\(isFlippedH ? "Yes" : "No") / \(isFlippedV ? "Yes" : "No")")
        }
      }
    }
  }
}

#Preview {
  ScrollView {
    GeometryView()
      .padding(20)
  }
  .frame(width: 320, height: 500)
}

