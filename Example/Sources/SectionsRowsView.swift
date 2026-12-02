import InspectorKit
import SwiftUI

struct SectionsRowsView: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      InspectorSection("Image Info") {
        SubsectionHeader("Metadata")
        InspectorRow(label: "Format", value: "PNG")
        InspectorRow(label: "Dimensions", value: "1024 × 768")
        InspectorRow(label: "File Size", value: "2.4 MB")
        InspectorRow(label: "Color Space", value: "sRGB")
      }
      
      InspectorSection("Composition") {
        SubsectionHeader("Effects") {
          InspectorPlusButton {
            print("Plus button clicked to add effect!")
          }
        }
        
        InspectorRow {
          Image(systemName: "circle.grid.3x3.fill")
            .foregroundStyle(.secondary)
          Text("Background Blur")
            .font(.system(size: 11))
          Spacer()
          Image(systemName: "arrow.turn.down.left")
            .font(.system(size: 9))
            .foregroundStyle(.tertiary)
        }
        
        InspectorRow {
          Image(systemName: "circle.circle")
            .foregroundStyle(.secondary)
          Text("Fade")
            .font(.system(size: 11))
          Spacer()
          Image(systemName: "arrow.turn.down.left")
            .font(.system(size: 9))
            .foregroundStyle(.tertiary)
        }
      }
    }
  }
}

#Preview {
  ScrollView {
    SectionsRowsView()
      .padding(20)
  }
  .frame(width: 320, height: 500)
}


