import DesignSystem
import SwiftUI

// MARK: - Custom Corner Icons

struct CornerShapeIcon: View {
  @Environment(\.design) var ds
  var body: some View {
    Path { path in
      path.move(to: CGPoint(x: 2, y: 12))
      path.addLine(to: CGPoint(x: 2, y: 8))
      path.addQuadCurve(to: CGPoint(x: 8, y: 2), control: CGPoint(x: 2, y: 2))
      path.addLine(to: CGPoint(x: 12, y: 2))
    }
    .stroke(ds.colors.textSecondary, lineWidth: 1.5)
    .frame(width: 12, height: 12)
  }
}

struct RoundedSquareIcon: View {
  @Environment(\.design) var ds
  var body: some View {
    RoundedRectangle(cornerRadius: 3)
      .stroke(ds.colors.textSecondary, lineWidth: 1.2)
      .frame(width: 10, height: 10)
  }
}

public struct CornerSmoothingIcon: View {
  @Environment(\.design) var ds

  public init() {}

  public var body: some View {
    Path { path in
      path.move(to: CGPoint(x: 2, y: 12))
      path.addQuadCurve(to: CGPoint(x: 12, y: 2), control: CGPoint(x: 4, y: 4))
    }
    .stroke(ds.colors.textSecondary, lineWidth: 1.5)
    .frame(width: 14, height: 14)
  }
}

public struct IndependentCornersIcon: View {
  @Environment(\.design) var ds

  public init() {}

  public var body: some View {
    Path { path in
      path.move(to: CGPoint(x: 2, y: 5))
      path.addQuadCurve(to: CGPoint(x: 5, y: 2), control: CGPoint(x: 2, y: 2))
      
      path.move(to: CGPoint(x: 9, y: 2))
      path.addQuadCurve(to: CGPoint(x: 12, y: 5), control: CGPoint(x: 12, y: 2))
      
      path.move(to: CGPoint(x: 12, y: 9))
      path.addQuadCurve(to: CGPoint(x: 9, y: 12), control: CGPoint(x: 12, y: 12))
      
      path.move(to: CGPoint(x: 5, y: 12))
      path.addQuadCurve(to: CGPoint(x: 2, y: 9), control: CGPoint(x: 2, y: 12))
    }
    .stroke(ds.colors.textSecondary, lineWidth: 1.5)
    .frame(width: 14, height: 14)
  }
}

// MARK: - CornerFields Component

/// A layout panel showing corner shape selection and corner radius controls.
public struct CornerFields: View {
  @Binding var cornerRadius: Int
  @Binding var cornerShape: String
  
  let cornerShapes: [String] = ["Rounded", "Cut", "Squircle"]
  @Environment(\.design) var ds

  public init(cornerRadius: Binding<Int>, cornerShape: Binding<String>) {
    self._cornerRadius = cornerRadius
    self._cornerShape = cornerShape
  }

  public var body: some View {
    HStack(spacing: ds.spacing.sm) {
      InspectorDropdown(
        selection: $cornerShape,
        options: cornerShapes
      ) {
        CornerShapeIcon()
      }
      
      DragStepperField(value: $cornerRadius, range: 0...999) {
        RoundedSquareIcon()
      }
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var radius = 8
    @State private var shape = "Rounded"

    var body: some View {
      CornerFields(
        cornerRadius: $radius,
        cornerShape: $shape
      )
      .padding()
      .frame(width: 320)
    }
  }
  return PreviewContainer()
}
