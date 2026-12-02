import DesignSystem
import SwiftUI

/// A stop marker on the gradient-stops bar.
public struct FillGradientStop: Identifiable, Sendable {
  public let id: Int
  /// Position along the bar as a fraction of its width (`0…1`, marker centered on it).
  public let fraction: Double
  public let color: Color
  public let isSelected: Bool

  public init(id: Int, fraction: Double, color: Color, isSelected: Bool = false) {
    self.id = id
    self.fraction = fraction
    self.color = color
    self.isSelected = isSelected
  }
}

/// The gradient mode of the fill-editor popover: gradient-type row, stops bar, source
/// switch, `ColorPanel` for the selected stop, and the blend/opacity row. Render-only,
/// like its siblings.
public struct FillEditorGradient: View {
  let gradientType: String
  let gradientTypeOptions: [String]
  let stops: [FillGradientStop]
  let source: String
  let sourceOptions: [String]
  let blendMode: String
  let blendModeOptions: [String]
  let opacity: Int
  let panel: ColorPanel
  let onModeChange: (FillEditorMode) -> Void
  let onClose: () -> Void
  let onGradientTypeChange: (String) -> Void
  let onAddStop: () -> Void
  let onStopSelect: (Int) -> Void
  let onReverseStops: () -> Void
  let onRotate: () -> Void
  let onSourceChange: (String) -> Void
  let onBlendModeChange: (String) -> Void
  let onOpacityChange: (Int) -> Void

  @Environment(\.design) var ds
  @State private var typeMenuController = InspectorMenuController()

  /// `sourceOptions` empty (the default) hides the Custom/Variables source switch and the
  /// card shrinks accordingly — pass options to show it once variables exist.
  public init(
    gradientType: String = "Linear · Classic",
    gradientTypeOptions: [String] = ["Linear · Classic", "Radial", "Angular"],
    stops: [FillGradientStop],
    source: String = "Custom",
    sourceOptions: [String] = [],
    blendMode: String = "Normal",
    blendModeOptions: [String] = ["Normal", "Multiply", "Screen", "Overlay", "Darken", "Lighten"],
    opacity: Int = 100,
    panel: ColorPanel,
    onModeChange: @escaping (FillEditorMode) -> Void = { _ in },
    onClose: @escaping () -> Void = {},
    onGradientTypeChange: @escaping (String) -> Void = { _ in },
    onAddStop: @escaping () -> Void = {},
    onStopSelect: @escaping (Int) -> Void = { _ in },
    onReverseStops: @escaping () -> Void = {},
    onRotate: @escaping () -> Void = {},
    onSourceChange: @escaping (String) -> Void = { _ in },
    onBlendModeChange: @escaping (String) -> Void = { _ in },
    onOpacityChange: @escaping (Int) -> Void = { _ in }
  ) {
    self.gradientType = gradientType
    self.gradientTypeOptions = gradientTypeOptions
    self.stops = stops
    self.source = source
    self.sourceOptions = sourceOptions
    self.blendMode = blendMode
    self.blendModeOptions = blendModeOptions
    self.opacity = opacity
    self.panel = panel
    self.onModeChange = onModeChange
    self.onClose = onClose
    self.onGradientTypeChange = onGradientTypeChange
    self.onAddStop = onAddStop
    self.onStopSelect = onStopSelect
    self.onReverseStops = onReverseStops
    self.onRotate = onRotate
    self.onSourceChange = onSourceChange
    self.onBlendModeChange = onBlendModeChange
    self.onOpacityChange = onOpacityChange
  }

  // Vertical rhythm from the Sketch master; the column is 248pt wide inset 20pt.
  private enum Layout {
    static let cardSize = CGSize(width: 288, height: 484)
    static let columnInset: CGFloat = 20
    static let headerTop: CGFloat = 16
    static let headerHeight: CGFloat = 26
    static let typeRowTop: CGFloat = 12
    static let typeRowHeight: CGFloat = 18
    static let stopsRowTop: CGFloat = 10
    static let stopsRowHeight: CGFloat = 18
    static let sourceTop: CGFloat = 8
    static let sourceHeight: CGFloat = 26
    static let panelTop: CGFloat = 12
    static let blendRowTop: CGFloat = 12
    static let rowHeight: CGFloat = 22
    static let stopsBar = CGRect(x: 28, y: 6, width: 180, height: 6)
    static let stopSize: CGFloat = 18
  }

  private var cardHeight: CGFloat {
    sourceOptions.isEmpty
      ? Layout.cardSize.height - Layout.sourceTop - Layout.sourceHeight
      : Layout.cardSize.height
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      FillEditorHeader(
        glyph: "paintbrush.pointed", selection: .gradient,
        onModeChange: onModeChange, onClose: onClose
      )
      .frame(height: Layout.headerHeight)
      .padding(.top, Layout.headerTop)
      gradientTypeRow
        .frame(height: Layout.typeRowHeight)
        .padding(.top, Layout.typeRowTop)
      stopsRow
        .frame(height: Layout.stopsRowHeight)
        .padding(.top, Layout.stopsRowTop)
      if !sourceOptions.isEmpty {
        InspectorDuoSegmentControl(
          selection: source, options: sourceOptions, onChange: onSourceChange
        )
        .padding(.top, Layout.sourceTop)
      }
      panel
        .padding(.top, Layout.panelTop)
      blendRow
        .frame(height: Layout.rowHeight)
        .padding(.top, Layout.blendRowTop)
      Spacer(minLength: 0)
    }
    .padding(.horizontal, Layout.columnInset)
    .frame(width: Layout.cardSize.width, height: cardHeight)
    .background(
      RoundedRectangle(cornerRadius: ds.radius.inspectorPopoverCornerRadius)
        .fill(ds.colors.surface)
    )
  }

  // MARK: - Gradient type row

  private var gradientTypeRow: some View {
    ZStack {
      HStack(spacing: 0) {
        Image(systemName: "drop.halffull")
          .font(.system(size: 13))
          .foregroundStyle(ds.colors.textPrimary)
          .frame(width: 20)
        Spacer(minLength: 0)
        Button(action: onAddStop) {
          Image(systemName: "plus.circle")
            .font(.system(size: 13))
            .foregroundStyle(ds.colors.textSecondary)
            .frame(width: 16)
        }
        .buttonStyle(.plain)
      }
      Button {
        typeMenuController.present(options: gradientTypeOptions, selected: gradientType) {
          onGradientTypeChange($0)
        }
      } label: {
        // Slightly negative: the chevron glyph carries ~3pt of leading bearing in its
        // image box; the design has a 2.5pt visual gap after the text.
        HStack(spacing: -2.5) {
          Text(gradientType)
            .font(.system(size: 12.5, weight: .medium))
            // CoreText's system-font tracking runs tighter than Sketch's raw advances
            // at this size; the design's letterspacing is the reference.
            .kerning(0.3)
            .foregroundStyle(ds.colors.textPrimary)
          Image(systemName: "chevron.up.chevron.down")
            .font(.system(size: 9, weight: .medium))
            .foregroundStyle(ds.colors.textSecondary)
        }
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .background(InspectorMenuAnchor(controller: typeMenuController))
      // The design centers the TEXT alone and tacks the chevron after it; a centered
      // text+chevron group sits half the chevron's width to the left of that.
      .offset(x: 5.25)
    }
  }

  // MARK: - Stops row

  private var stopsRow: some View {
    ZStack(alignment: .topLeading) {
      Color.clear
      Image(systemName: "arrow.left.arrow.right")
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(ds.colors.textSecondary)
        .frame(width: 16, height: Layout.stopsRowHeight)
        .contentShape(Rectangle())
        .onTapGesture(perform: onReverseStops)
      RoundedRectangle(cornerRadius: 3)
        .fill(Color(red: 216 / 255, green: 216 / 255, blue: 216 / 255))
        .frame(width: Layout.stopsBar.width, height: Layout.stopsBar.height)
        .offset(x: Layout.stopsBar.minX, y: Layout.stopsBar.minY)
      ForEach(stops) { stop in
        Circle()
          .fill(stop.color)
          .overlay(
            Circle().strokeBorder(
              stop.isSelected
                ? ds.colors.accent
                : Color(red: 176 / 255, green: 176 / 255, blue: 176 / 255),
              lineWidth: stop.isSelected ? 2.5 : 1.5)
          )
          .frame(width: Layout.stopSize, height: Layout.stopSize)
          .offset(
            x: Layout.stopsBar.minX + stop.fraction * Layout.stopsBar.width
              - Layout.stopSize / 2)
          .onTapGesture { onStopSelect(stop.id) }
      }
      Image(systemName: "arrow.turn.up.right")
        .font(.system(size: 11, weight: .medium))
        .foregroundStyle(ds.colors.textSecondary)
        .frame(width: 16, height: Layout.stopsRowHeight)
        .contentShape(Rectangle())
        .offset(x: 226)
        .onTapGesture(perform: onRotate)
    }
  }

  // MARK: - Blend row

  private var blendRow: some View {
    HStack(spacing: ds.spacing.sm) {
      InspectorDropdown(
        icon: "drop",
        selection: Binding(get: { blendMode }, set: { onBlendModeChange($0) }),
        options: blendModeOptions
      )
      .frame(width: 160)
      DragStepperField(
        value: Binding(get: { opacity }, set: { onOpacityChange($0) }),
        range: 0...100,
        suffix: "%"
      ) {
        Image(systemName: "circle.lefthalf.filled")
          .font(.system(size: 12))
      }
      .frame(width: 80)
    }
  }
}

// MARK: - Fixtures

/// Static content shared by the `#Preview` and the snapshot test.
public enum FillEditorGradientFixtures {
  /// The two-stop state drawn in the Sketch master: selected white stop near the left end,
  /// unselected light-gray stop near the right end.
  public static func stops() -> [FillGradientStop] {
    [
      FillGradientStop(id: 0, fraction: 5.0 / 180.0, color: .white, isSelected: true),
      FillGradientStop(
        id: 1, fraction: 177.0 / 180.0,
        color: Color(red: 238 / 255, green: 238 / 255, blue: 238 / 255)),
    ]
  }
}

#Preview {
  FillEditorGradient(
    stops: FillEditorGradientFixtures.stops(),
    sourceOptions: ["Custom", "Variables"],
    panel: FillEditorColorFixtures.panel()
  )
  .compositingGroup()
  .shadow(
    color: FillEditorImage.popoverShadow.color,
    radius: FillEditorImage.popoverShadow.radius,
    y: FillEditorImage.popoverShadow.y)
  .padding(40)
}
