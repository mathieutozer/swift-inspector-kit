import DesignSystem
import SwiftUI

// MARK: - Triangle Shapes for Flip Icons

struct RightTriangle: Shape {
  let isLeft: Bool
  func path(in rect: CGRect) -> Path {
    var path = Path()
    if isLeft {
      path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
      path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
    } else {
      path.move(to: CGPoint(x: rect.minX, y: rect.minY))
      path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
    }
    path.closeSubpath()
    return path
  }
}

struct TopBottomTriangle: Shape {
  let isTop: Bool
  func path(in rect: CGRect) -> Path {
    var path = Path()
    if isTop {
      path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
    } else {
      path.move(to: CGPoint(x: rect.minX, y: rect.minY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
      path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
    }
    path.closeSubpath()
    return path
  }
}

// MARK: - Custom Axis Icons

struct XCoordinateIcon: View {
  @Environment(\.design) var ds
  var isEnabled: Bool = true
  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 2)
        .stroke(isEnabled ? ds.colors.textSecondary : ds.colors.textTertiary, lineWidth: 1)
        .frame(width: 10, height: 10)
      Rectangle()
        .fill(isEnabled ? ds.colors.textSecondary : ds.colors.textTertiary)
        .frame(width: 1.5, height: 10)
        .offset(x: -4)
    }
    .frame(width: 12, height: 12)
  }
}

struct YCoordinateIcon: View {
  @Environment(\.design) var ds
  var isEnabled: Bool = true
  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 2)
        .stroke(isEnabled ? ds.colors.textSecondary : ds.colors.textTertiary, lineWidth: 1)
        .frame(width: 10, height: 10)
      Rectangle()
        .fill(isEnabled ? ds.colors.textSecondary : ds.colors.textTertiary)
        .frame(width: 10, height: 1.5)
        .offset(y: -4)
    }
    .frame(width: 12, height: 12)
  }
}

struct YSecondaryCoordinateIcon: View {
  @Environment(\.design) var ds
  var isEnabled: Bool = true
  var body: some View {
    ZStack {
      RoundedRectangle(cornerRadius: 2)
        .stroke(isEnabled ? ds.colors.textSecondary : ds.colors.textTertiary, lineWidth: 1)
        .frame(width: 10, height: 10)
      Rectangle()
        .fill(isEnabled ? ds.colors.textSecondary : ds.colors.textTertiary)
        .frame(width: 10, height: 1.5)
        .offset(y: 4)
    }
    .frame(width: 12, height: 12)
  }
}

// MARK: - TransformFields Component

/// A layout panel showing X/Y position fields, optional secondary/offset fields,
/// rotation, and flip horizontal/vertical controls.
public struct TransformFields: View {
  @Binding var x: Int
  @Binding var y: Int
  @Binding var rotation: Int
  @Binding var isFlippedHorizontal: Bool
  @Binding var isFlippedVertical: Bool
  
  // Optional secondary coordinates (e.g. alignment offset or constraints).
  // If nil, they are displayed as disabled/placeholder value 0 matching shot3.png.
  var x2: Binding<Int>? = nil
  var y2: Binding<Int>? = nil
  
  @Environment(\.design) var ds

  public init(
    x: Binding<Int>,
    y: Binding<Int>,
    rotation: Binding<Int>,
    isFlippedHorizontal: Binding<Bool>,
    isFlippedVertical: Binding<Bool>,
    x2: Binding<Int>? = nil,
    y2: Binding<Int>? = nil
  ) {
    self._x = x
    self._y = y
    self._rotation = rotation
    self._isFlippedHorizontal = isFlippedHorizontal
    self._isFlippedVertical = isFlippedVertical
    self.x2 = x2
    self.y2 = y2
  }

  public var body: some View {
    InspectorGroup {
      // Row 1: X and Y position
      InspectorRow {
        DragStepperField(label: "X", value: $x)
          .frame(width: 80)
        DragStepperField(label: "Y", value: $y)
          .frame(width: 80)
      }
      

      // Row 2: Secondary / Offset X and Y (or disabled placeholders)
//      HStack(spacing: ds.spacing.sm) {
//        if let x2 = x2 {
//          DragStepperField(label: "X", value: x2)
//        } else {
//          // Disabled representation matching shot3.png
//          DragStepperField(label: "X", value: .constant(0))
//            .disabled(true)
//            .opacity(0.5)
//        }
//
//        if let y2 = y2 {
//          DragStepperField(label: "Y", value: y2)
//        } else {
//          // Disabled representation matching shot3.png
//          DragStepperField(label: "Y", value: .constant(0))
//            .disabled(true)
//            .opacity(0.5)
//        }
//      }

      // Row 3: Rotation & Flips
      InspectorRow {
        // Rotation
        DragStepperField(icon: "arrow.clockwise", value: $rotation, range: -360...360, suffix: "°")
          .frame(width: 80)
        
        // Flip Horizontal Button
        Button {
          isFlippedHorizontal.toggle()
        } label: {
          HStack(spacing: 1.5) {
            RightTriangle(isLeft: true)
              .stroke(isFlippedHorizontal ? Color.white : ds.colors.textSecondary, lineWidth: 1)
              .frame(width: 4, height: 8)
            RightTriangle(isLeft: false)
              .stroke(isFlippedHorizontal ? Color.white : ds.colors.textSecondary, lineWidth: 1)
              .frame(width: 4, height: 8)
          }
          .frame(width: 14, height: 14)
        }
        .buttonStyle(.plain)
        .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
        .padding(.horizontal, ds.spacing.inspectorFieldVerticalPadding + 2)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .fill(isFlippedHorizontal ? ds.colors.accent : ds.colors.inspectorFieldBackground)
        )
        .overlay(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .strokeBorder(isFlippedHorizontal ? ds.colors.accent : Color.clear, lineWidth: 0.0)
        )

        // Flip Vertical Button
        Button {
          isFlippedVertical.toggle()
        } label: {
          VStack(spacing: 1.5) {
            TopBottomTriangle(isTop: true)
              .stroke(isFlippedVertical ? Color.white : ds.colors.textSecondary, lineWidth: 1)
              .frame(width: 8, height: 4)
            TopBottomTriangle(isTop: false)
              .stroke(isFlippedVertical ? Color.white : ds.colors.textSecondary, lineWidth: 1)
              .frame(width: 8, height: 4)
          }
          .frame(width: 14, height: 14)
        }
        .buttonStyle(.plain)
        .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
        .padding(.horizontal, ds.spacing.inspectorFieldVerticalPadding + 2)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .fill(isFlippedVertical ? ds.colors.accent : ds.colors.inspectorFieldBackground)
        )
        .overlay(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .strokeBorder(isFlippedVertical ? ds.colors.accent : Color.clear, lineWidth: 0.0)
        )
      }
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var x = 120
    @State private var y = 80
    @State private var rotation = 0
    @State private var isFlippedH = false
    @State private var isFlippedV = false

    var body: some View {
      TransformFields(
        x: $x,
        y: $y,
        rotation: $rotation,
        isFlippedHorizontal: $isFlippedH,
        isFlippedVertical: $isFlippedV
      )
      .padding()
      .frame(width: 320)
    }
  }
  return PreviewContainer()
}
