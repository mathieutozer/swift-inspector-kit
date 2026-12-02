import DesignSystem
import SwiftUI

/// Shared header row of the fill-editor popovers: a leading tool glyph, the centered
/// `FillModePicker`, and a trailing close button.
struct FillEditorHeader: View {
  let glyph: String
  let selection: FillEditorMode
  let onModeChange: (FillEditorMode) -> Void
  let onClose: () -> Void

  @Environment(\.design) var ds

  var body: some View {
    ZStack {
      HStack(spacing: 0) {
        Image(systemName: glyph)
          .font(.system(size: 14))
          .foregroundStyle(ds.colors.textPrimary)
          .frame(width: 20)
        Spacer(minLength: 0)
        Button(action: onClose) {
          Image(systemName: "xmark.circle")
            .font(.system(size: 13))
            .foregroundStyle(ds.colors.textSecondary)
            .frame(width: 16)
        }
        .buttonStyle(.plain)
      }
      FillModePicker(selection: selection, onChange: onModeChange)
    }
  }
}

/// The solid-color mode of the fill-editor popover: source switch (Custom / Variables),
/// the `ColorPanel`, and a blend-mode row. Render-only, like its `FillEditorImage`
/// sibling; the configured `ColorPanel` comes in as a child so fixtures build it once.
public struct FillEditorColor: View {
  let source: String
  let sourceOptions: [String]
  let blendMode: String
  let blendModeOptions: [String]
  let panel: ColorPanel
  let onModeChange: (FillEditorMode) -> Void
  let onClose: () -> Void
  let onSourceChange: (String) -> Void
  let onBlendModeChange: (String) -> Void

  @Environment(\.design) var ds

  /// `sourceOptions` empty (the default) hides the Custom/Variables source switch and the
  /// card shrinks accordingly — pass options to show it once variables exist.
  public init(
    source: String = "Custom",
    sourceOptions: [String] = [],
    blendMode: String = "Normal",
    blendModeOptions: [String] = ["Normal", "Multiply", "Screen", "Overlay", "Darken", "Lighten"],
    panel: ColorPanel,
    onModeChange: @escaping (FillEditorMode) -> Void = { _ in },
    onClose: @escaping () -> Void = {},
    onSourceChange: @escaping (String) -> Void = { _ in },
    onBlendModeChange: @escaping (String) -> Void = { _ in }
  ) {
    self.source = source
    self.sourceOptions = sourceOptions
    self.blendMode = blendMode
    self.blendModeOptions = blendModeOptions
    self.panel = panel
    self.onModeChange = onModeChange
    self.onClose = onClose
    self.onSourceChange = onSourceChange
    self.onBlendModeChange = onBlendModeChange
  }

  // Vertical rhythm from the Sketch master; the column is 248pt wide inset 20pt.
  private enum Layout {
    static let cardSize = CGSize(width: 288, height: 436)
    static let columnInset: CGFloat = 20
    static let headerTop: CGFloat = 16
    static let headerHeight: CGFloat = 26
    static let sourceTop: CGFloat = 12
    static let sourceHeight: CGFloat = 26
    static let panelTop: CGFloat = 12
    static let separatorTop: CGFloat = 12
    static let blendRowTop: CGFloat = 9
    static let rowHeight: CGFloat = 22
  }

  private var cardHeight: CGFloat {
    sourceOptions.isEmpty
      ? Layout.cardSize.height - Layout.sourceTop - Layout.sourceHeight
      : Layout.cardSize.height
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      FillEditorHeader(
        glyph: "eyedropper", selection: .color, onModeChange: onModeChange, onClose: onClose
      )
      .frame(height: Layout.headerHeight)
      .padding(.top, Layout.headerTop)
      if !sourceOptions.isEmpty {
        InspectorDuoSegmentControl(
          selection: source, options: sourceOptions, onChange: onSourceChange
        )
        .padding(.top, Layout.sourceTop)
      }
      panel
        .padding(.top, Layout.panelTop)
      Rectangle()
        .fill(ds.colors.separator)
        .frame(height: 1)
        .padding(.top, Layout.separatorTop)
      InspectorDropdown(
        icon: "drop",
        selection: Binding(get: { blendMode }, set: { onBlendModeChange($0) }),
        options: blendModeOptions
      )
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
}

// MARK: - Fixtures

/// Static content shared by the `#Preview`s and the snapshot tests, so they can't drift.
public enum FillEditorColorFixtures {
  /// The `ColorPanel` state drawn in the Sketch masters: gray #D8D8D8 at 100% alpha with
  /// the red default hue. Knob fractions are the master's literal knob positions.
  @MainActor public static func panel() -> ColorPanel {
    ColorPanel(
      hueColor: Color(red: 224 / 255, green: 32 / 255, blue: 32 / 255),
      sbKnobPosition: CGPoint(x: 2.0 / 234.0, y: 40.0 / 136.0),
      hueFraction: 0,
      alphaFraction: 1,
      alphaKnobColor: Color(white: 240 / 255),
      channels: [ColorChannel("R", 216), ColorChannel("G", 216), ColorChannel("B", 216)],
      alphaValue: 100,
      hexString: "D8D8D8"
    )
  }
}

#Preview {
  FillEditorColor(
    sourceOptions: ["Custom", "Variables"], panel: FillEditorColorFixtures.panel())
    .compositingGroup()
    .shadow(
      color: FillEditorImage.popoverShadow.color,
      radius: FillEditorImage.popoverShadow.radius,
      y: FillEditorImage.popoverShadow.y)
    .padding(40)
}
