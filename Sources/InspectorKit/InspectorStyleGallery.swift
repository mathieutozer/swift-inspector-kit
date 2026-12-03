#if os(macOS) && DEBUG
  import DesignSystem
  import SwiftUI

  /// One inspector built from the kit's controls, for comparing the classic and fluid looks
  /// side by side. Only in previews.
  private struct InspectorStyleSample: View {
    @State private var opacity = 0.8
    @State private var width = "1552"
    @State private var height = "1012"
    @State private var locked = true
    @State private var hSizing = "Fixed"
    @State private var vSizing = "Fixed"
    @State private var x = 120
    @State private var y = 80
    @State private var rotation = 0
    @State private var flipH = true
    @State private var flipV = false
    @State private var blend = "Normal"
    @State private var align = "Center"
    @State private var tags: Set<String> = ["Color"]
    @State private var url = "http://127.0.0.1:8188"
    @State private var prompt = "A lighthouse keeper at dusk, rain on the glass"
    @State private var aspect = "16:9"
    @State private var source = "Custom"
    @State private var fillMode = FillEditorMode.color
    @State private var shot = "Close-up"
    @State private var light: String? = "Noon"
    @State private var seed = 42
    @Environment(\.design) private var ds

    var body: some View {
      VStack(spacing: 0) {
        VStack(alignment: .leading, spacing: 14) {
          InspectorSegmentedContainer(
            content: InspectorSegmentControl(
              selection: $align, options: ["Left", "Center", "Right"]
            ) { Text($0).font(.system(size: 10, weight: .medium)) })

          InspectorSection("Size") {
            InspectorGroup {
              DimensionFields(
                widthBinding: $width, heightBinding: $height, isAspectRatioLocked: $locked,
                horizontalSizing: $hSizing, verticalSizing: $vSizing)
              TransformFields(
                x: $x, y: $y, rotation: $rotation, isFlippedHorizontal: $flipH,
                isFlippedVertical: $flipV)
            }
          }

          InspectorSection("Layer", headerActions: { InspectorPlusButton {} }) {
            InspectorGroup {
              InspectorDropdown(
                icon: "drop", selection: $blend,
                options: ["Normal", "Multiply", "Screen", "Overlay"])
              SliderRow(label: "Opacity", value: $opacity, range: 0...1, format: "%.2f")
              HStack(spacing: 6) {
                ForEach(["All", "Color", "Black & White"], id: \.self) { tag in
                  InspectorToggleChip(tag, isSelected: tags.contains(tag)) {
                    if tags.contains(tag) { tags.remove(tag) } else { tags.insert(tag) }
                  }
                }
              }
              HStack(spacing: 6) {
                InspectorChip("Watercolor Wash", options: ["Watercolor Wash", "Ink"]) { _ in }
                InspectorChip("Exposition", icon: "book.fill", iconPosition: .leading)
              }
            }
          }

          InspectorSection("Render") {
            InspectorGroup {
              InspectorTextField(label: "Server", icon: "network", value: $url)
              DebouncedTextEditor(storeValue: prompt) { prompt = $0 }
                .frame(height: 64)
              InspectorPickerField(
                "Time of day",
                selection: $light,
                items: [
                  ("Dawn", "sunrise"), ("Noon", "sun.max"), ("Golden hour", "sun.haze"),
                  ("Dusk", "sunset"),
                ].map { InspectorPickerItem(id: $0.0, title: $0.0, visual: .icon($0.1)) },
                searchPrompt: "Search times")
              DragStepperField(label: "Seed", value: $seed, showStepper: true)
              VisualAspectPicker(selection: $aspect)
              HStack(spacing: 8) {
                ForEach(
                  [("Close-up", "person.crop.square"), ("Wide", "arrow.up.left.and.down.right")],
                  id: \.0
                ) { option in
                  InspectorOptionButton(option.0, icon: option.1, isSelected: shot == option.0) {
                    shot = option.0
                  }
                }
              }
              HStack {
                FillModePicker(selection: fillMode) { fillMode = $0 }
                InspectorDuoSegmentControl(
                  selection: source, options: ["Custom", "Variables"]
                ) { source = $0 }
              }
              HStack(spacing: 10) {
                ReferenceTile(
                  title: "Heathcliff", badge: .pin,
                  textSwitch: .init(state: .on, help: "", action: {}),
                  imageSwitch: .init(state: .off, help: "", action: {}),
                  action: {}
                ) { Color.brown }
                ReferenceTile(
                  title: "Lockwood",
                  textSwitch: .init(state: .off, help: "", action: {}),
                  imageSwitch: .init(state: .overLimit, help: "", action: {}),
                  action: {}
                ) { Color.teal }
              }
            }
          }

          InspectorSection("Actions") {
            InspectorGroup {
              HStack {
                InspectorButton("Draft with AI", icon: "sparkles") {}
                InspectorButton("Clear", role: .destructive) {}
                InspectorButton(icon: "trash", role: .destructive) {}
              }
              GenerateButton(label: "Generate", icon: "sparkles") {}
            }
          }
        }
        .padding(12)
        Spacer(minLength: 0)
      }
      .frame(width: 300)
      .background(ds.colors.background)
    }
  }

  private struct InspectorStyleComparison: View {
    var body: some View {
      HStack(alignment: .top, spacing: 1) {
        column("Classic", .classic)
        column("Fluid", .fluid)
      }
      .background(Color.gray.opacity(0.3))
    }

    private func column(_ title: String, _ style: InspectorStyle) -> some View {
      VStack(spacing: 0) {
        Text(style.isFluid || style == .classic ? title : "\(title) (needs macOS 26)")
          .font(.headline)
          .frame(maxWidth: .infinity)
          .padding(6)
          .background(.bar)
        InspectorStyleSample().inspectorStyle(style)
      }
      .frame(width: 300)
    }
  }

  #Preview("Classic vs Fluid") {
    InspectorStyleComparison()
      .frame(height: 900)
  }

  #Preview("Classic vs Fluid, dark") {
    InspectorStyleComparison()
      .frame(height: 900)
      .preferredColorScheme(.dark)
  }
#endif
