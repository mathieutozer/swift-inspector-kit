import InspectorKit
import SwiftUI

// MARK: - Custom Font Icons

struct LetterSpacingIcon: View {
  @Environment(\.design) var ds
  var body: some View {
    Text("aA")
      .font(.system(size: 8, weight: .bold))
      .foregroundStyle(ds.colors.textSecondary)
  }
}

struct LineHeightIcon: View {
  @Environment(\.design) var ds
  var body: some View {
    HStack(spacing: 1) {
      Image(systemName: "arrow.up.and.down")
        .font(.system(size: 8))
      Text("A")
        .font(.system(size: 8, weight: .bold))
    }
    .foregroundStyle(ds.colors.textSecondary)
  }
}

struct ParagraphSpacingIcon: View {
  @Environment(\.design) var ds
  var body: some View {
    Image(systemName: "arrow.up.and.down.line.horizontal.3")
      .font(.system(size: 8))
      .foregroundStyle(ds.colors.textSecondary)
  }
}

struct ParagraphIndentIcon: View {
  @Environment(\.design) var ds
  var body: some View {
    HStack(spacing: 1) {
      Text("¶")
        .font(.system(size: 8, weight: .bold))
      Image(systemName: "arrow.right")
        .font(.system(size: 6))
    }
    .foregroundStyle(ds.colors.textSecondary)
  }
}

// MARK: - ReferenceInspectorView

struct ReferenceInspectorView: View {
  // Layout & Dimensions
  @State private var x = 120
  @State private var y = 80
  @State private var width = "1552"
  @State private var height = "1012"
  @State private var isAspectRatioLocked = true
  @State private var horizontalSizing = "Fixed"
  @State private var verticalSizing = "Fixed"

  // Type (Font Picker - shot4.png)
  @State private var fontFamily = "SF Pro"
  @State private var fontWeight = "Semibold"
  @State private var fontSize = 10
  @State private var letterSpacing = 10
  @State private var lineHeight = 0 // 0 represents "auto"
  @State private var paragraphSpacing = 0
  @State private var paragraphIndent = 0
  @State private var horizontalAlign = "Left"
  @State private var verticalAlign = "Top"
  @State private var textCase = "Aa"
  @State private var isUnderline = false
  @State private var isStrikethrough = false

  // Style
  @State private var layerStyle = "No Layer Style"
  @State private var blendMode = "Normal"
  @State private var layerOpacity = 100

  // Corners
  @State private var cornerRadius = 0
  @State private var cornerShape = "Rounded"
  @State private var isSmoothingActive = false
  @State private var isIndependentCornersActive = false

  // Fills
  @State private var isFillOn = true
  @State private var fillColor = Color(red: 0.29, green: 0.38, blue: 0.70) // #4A60B2
  @State private var fillOpacity = 100
  @State private var isFillSelected = true

  // Rotation & Flips
  @State private var rotation = 0
  @State private var isFlippedH = false
  @State private var isFlippedV = false

  @Environment(\.design) var ds

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      // 1. Layout Section (shot2.png & shot3.png)
      InspectorSection("Layout", headerActions: {
        HStack(spacing: 8) {
          Button {} label: {
            Image(systemName: "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left")
              .font(.system(size: 10))
          }
          .buttonStyle(.plain)
          
          Button {} label: {
            Image(systemName: "plus")
              .font(.system(size: 10))
          }
          .buttonStyle(.plain)
        }
      }) {
        DimensionFields(
          widthBinding: $width,
          heightBinding: $height,
          isAspectRatioLocked: $isAspectRatioLocked,
          horizontalSizing: $horizontalSizing,
          verticalSizing: $verticalSizing
        ) {
          width = "800"
          height = "600"
        }
        
        TransformFields(
          x: $x,
          y: $y,
          rotation: $rotation,
          isFlippedHorizontal: $isFlippedH,
          isFlippedVertical: $isFlippedV
        )
      }

      // 1b. Type / Font Picker Section (shot4.png)
      InspectorSection("Type", headerActions: {
        Button {} label: {
          Image(systemName: "square.stack.3d.up")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        VStack(spacing: ds.spacing.sm) {
          // Font Family Select
          InspectorDropdown(icon: nil, selection: $fontFamily, options: ["SF Pro", "Inter", "Helvetica", "Georgia"])
            .overlay(
              HStack {
                Spacer()
                Image(systemName: "arrow.up.right")
                  .font(.system(size: 8))
                  .foregroundStyle(ds.colors.textSecondary)
                  .padding(.trailing, ds.spacing.md)
              }
            )

          // Font Weight, Details Button, Size
          HStack(spacing: ds.spacing.sm) {
            InspectorDropdown(icon: nil, selection: $fontWeight, options: ["Regular", "Medium", "Semibold", "Bold"])
              .frame(maxWidth: .infinity)
            
            // Details Button
            Button {} label: {
              Image(systemName: "slider.horizontal.3")
                .font(.system(size: 10))
                .frame(width: 14, height: 14)
            }
            .buttonStyle(.plain)
            .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
            .padding(.horizontal, ds.spacing.inspectorFieldVerticalPadding + 2)
            .background(
              RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
                .fill(ds.colors.inspectorFieldBackground)
            )
            .overlay(
              RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
                .strokeBorder(Color.clear, lineWidth: 0.0)
            )
            
            DragStepperField(value: $fontSize, range: 1...200) {
              Text("A")
                .font(.system(size: 9, weight: .bold)) +
              Text("A")
                .font(.system(size: 7, weight: .bold))
                .baselineOffset(1)
            }
            .frame(width: 80)
          }

          // Letter Spacing, Line Height, Paragraph Spacing
          HStack(spacing: ds.spacing.sm) {
            DragStepperField(value: $letterSpacing, range: -100...100) {
              LetterSpacingIcon()
            }
            
            let lineHeightBinding = Binding<String>(
              get: { lineHeight == 0 ? "auto" : "\(lineHeight)" },
              set: { newValue in
                if newValue == "auto" {
                  lineHeight = 0
                } else if let val = Int(newValue) {
                  lineHeight = val
                }
              }
            )
            DragStepperField(stringValue: lineHeightBinding, range: 0...500) {
              LineHeightIcon()
            }
            
            DragStepperField(value: $paragraphSpacing, range: 0...100) {
              ParagraphSpacingIcon()
            }
          }

          // Paragraph Indent
          HStack(spacing: ds.spacing.sm) {
            DragStepperField(value: $paragraphIndent, range: 0...100) {
              ParagraphIndentIcon()
            }
            .frame(width: 80)
            Spacer()
          }

          // Horizontal Alignment Segment
          InspectorSegmentControl(selection: $horizontalAlign, options: ["Left", "Center", "Right", "Justify"]) { option in
            Image(systemName: option == "Left" ? "text.alignleft" : (option == "Center" ? "text.aligncenter" : (option == "Right" ? "text.alignright" : "text.justify")))
              .font(.system(size: 10))
          }

          // Vertical Alignment Segment
          InspectorSegmentControl(selection: $verticalAlign, options: ["Top", "Middle", "Bottom"]) { option in
            Image(systemName: option == "Top" ? "align.vertical.top" : (option == "Middle" ? "align.vertical.center" : (option == "Right" ? "align.vertical.bottom" : "align.vertical.bottom")))
              .font(.system(size: 10))
          }

          // Text Casing & Decoration Segments
          HStack(spacing: ds.spacing.sm) {
            InspectorSegmentControl(selection: $textCase, options: ["Aa", "AA", "aa"]) { option in
              Text(option)
                .font(.system(size: 10, weight: .medium))
            }
            
            HStack(spacing: 4) {
              Button {
                isUnderline.toggle()
              } label: {
                Text("Aa")
                  .font(.system(size: 10, weight: .medium))
                  .underline(true)
                  .frame(width: 24, height: 20)
              }
              .buttonStyle(.plain)
              .background(
                RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
                  .fill(isUnderline ? ds.colors.accent : ds.colors.inspectorFieldBackground)
              )
              .foregroundStyle(isUnderline ? Color.white : ds.colors.textSecondary)
              .overlay(
                RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
                  .strokeBorder(isUnderline ? ds.colors.accent : Color.clear, lineWidth: isUnderline ? 0.5 : 0.0)
              )

              Button {
                isStrikethrough.toggle()
              } label: {
                Text("Aa")
                  .font(.system(size: 10, weight: .medium))
                  .strikethrough(true)
                  .frame(width: 24, height: 20)
              }
              .buttonStyle(.plain)
              .background(
                RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
                  .fill(isStrikethrough ? ds.colors.accent : ds.colors.inspectorFieldBackground)
              )
              .foregroundStyle(isStrikethrough ? Color.white : ds.colors.textSecondary)
              .overlay(
                RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
                  .strokeBorder(isStrikethrough ? ds.colors.accent : Color.clear, lineWidth: isStrikethrough ? 0.5 : 0.0)
              )
            }
          }
        }
      }

      // 2. Style Section (shot2.png)
      InspectorSection("Style", headerActions: {
        Button {} label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        LayerStyleRow(styleName: layerStyle) {
          layerStyle = layerStyle == "No Layer Style" ? "Secondary Button Style" : "No Layer Style"
        }
        
        BlendModeOpacityRow(blendMode: $blendMode, opacity: $layerOpacity)
      }

      // 3. Corners Section (shot2.png)
      InspectorSection("Corners", headerActions: {
        HStack(spacing: 8) {
          Button {} label: {
            Image(systemName: "gearshape")
              .font(.system(size: 10))
          }
          .buttonStyle(.plain)
          
          Button {
            isSmoothingActive.toggle()
          } label: {
            CornerSmoothingIcon()
              .foregroundStyle(isSmoothingActive ? Color.accentColor : Color.secondary)
          }
          .buttonStyle(.plain)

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
      }

      // 4. Fills Section (shot1.png & shot2.png)
      InspectorSection("Fills", headerActions: {
        Button {} label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        ColorFillRow(
          isOn: $isFillOn,
          color: $fillColor,
          opacity: $fillOpacity,
          isSelected: $isFillSelected
        )
      }

      // 5. Borders Section (shot2.png)
      InspectorSection("Borders", headerActions: {
        Button {} label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        EmptyView()
      }

      // 6. Shadows Section (shot2.png)
      InspectorSection("Shadows", headerActions: {
        Button {} label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        EmptyView()
      }

      // 7. Inner Shadows Section (shot2.png)
      InspectorSection("Inner Shadows", headerActions: {
        Button {} label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        EmptyView()
      }

      // 8. Effects Section (shot2.png)
      InspectorSection("Effects", headerActions: {
        Button {} label: {
          Image(systemName: "plus")
            .font(.system(size: 10))
        }
        .buttonStyle(.plain)
      }) {
        EmptyView()
      }

      // 9. Export Section (shot2.png)
      InspectorSection("Export", headerActions: {
        HStack(spacing: 8) {
          Button {} label: {
            Image(systemName: "gearshape")
              .font(.system(size: 10))
          }
          .buttonStyle(.plain)
          
          Button {} label: {
            Image(systemName: "plus")
              .font(.system(size: 10))
          }
          .buttonStyle(.plain)
        }
      }) {
        EmptyView()
      }
    }
  }
}

#Preview {
  ScrollView {
    ReferenceInspectorView()
      .padding(20)
  }
  .frame(width: 320, height: 800)
}
