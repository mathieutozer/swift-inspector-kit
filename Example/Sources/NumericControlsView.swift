import InspectorKit
import SwiftUI

struct NumericControlsView: View {
  @State private var opacity: Double = 0.75
  @State private var blurRadius = 8
  @State private var cornerRadius = 0
  @State private var cornerShape = "Rounded"
  
  @State private var isSmoothingActive = false
  @State private var isIndependentCornersActive = false

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      InspectorSection("Slider Row") {
        SliderRow(label: "Opacity", value: $opacity, range: 0...1, format: "%.2f")
      }

      InspectorSection("Int Slider Row") {
        IntSliderRow(label: "Blur Radius", value: blurRadius, range: 0...40) { blurRadius = $0 }
      }

      InspectorSection("Corners", headerActions: {
        HStack(spacing: 8) {
          // Corner smoothing button
          Button {
            isSmoothingActive.toggle()
          } label: {
            CornerSmoothingIcon()
              .foregroundStyle(isSmoothingActive ? Color.accentColor : Color.secondary)
          }
          .buttonStyle(.plain)

          // Independent corners button
          Button {
            isIndependentCornersActive.toggle()
          } label: {
            IndependentCornersIcon()
              .foregroundStyle(isIndependentCornersActive ? Color.accentColor : Color.secondary)
          }
          .buttonStyle(.plain)
        }
      }) {
        CornerFields(cornerRadius: $cornerRadius, cornerShape: $cornerShape)
        
        VStack(alignment: .leading, spacing: 4) {
          InspectorRow(label: "Shape", value: cornerShape)
          InspectorRow(label: "Radius", value: "\(cornerRadius)")
          InspectorRow(label: "Smoothing", value: isSmoothingActive ? "Active" : "Standard")
          InspectorRow(label: "Independent", value: isIndependentCornersActive ? "Yes" : "No")
        }
      }
    }
  }
}

#Preview {
  ScrollView {
    NumericControlsView()
      .padding(20)
  }
  .frame(width: 320, height: 500)
}

