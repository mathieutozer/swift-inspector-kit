#if canImport(AppKit)
  import AppKit
#endif
#if canImport(UIKit)
  import UIKit
#endif
import DesignSystem
import SwiftUI

/// The image mode of the fill-editor popover (modeled on Sketch.app's fill popover; the
/// Color and Gradient variants share `FillModePicker` and the card chrome).
///
/// Render-only: every value comes in as a prop and every interaction leaves through a
/// closure — no store, no bindings held. The card is a fixed 288pt-wide popover surface;
/// heights follow the design master, which
/// the snapshot test in `InspectorKitSnapshotTests` pins pixel-for-pixel.
public struct FillEditorImage: View {
  let fillMode: String
  let fillModeOptions: [String]
  let blendMode: String
  let blendModeOptions: [String]
  let opacity: Int
  let libraryName: String
  let libraryOptions: [String]
  let thumbnails: [InspectorImage]
  let selectedThumbIndex: Int?
  let image: InspectorImage?
  let onChooseImage: () -> Void
  let onModeChange: (FillEditorMode) -> Void
  let onClose: () -> Void
  let onFillModeChange: (String) -> Void
  let onBlendModeChange: (String) -> Void
  let onOpacityChange: (Int) -> Void
  let onLibraryChange: (String) -> Void
  let onAddToLibrary: () -> Void
  let onThumbSelect: (Int) -> Void

  @Environment(\.design) var ds

  public init(
    fillMode: String,
    fillModeOptions: [String] = ["Fill", "Fit", "Stretch", "Tile"],
    blendMode: String,
    blendModeOptions: [String] = ["Normal", "Multiply", "Screen", "Overlay", "Darken", "Lighten"],
    opacity: Int,
    libraryName: String,
    libraryOptions: [String] = ["Global Images"],
    thumbnails: [InspectorImage],
    selectedThumbIndex: Int? = nil,
    image: InspectorImage? = nil,
    onChooseImage: @escaping () -> Void = {},
    onModeChange: @escaping (FillEditorMode) -> Void = { _ in },
    onClose: @escaping () -> Void = {},
    onFillModeChange: @escaping (String) -> Void = { _ in },
    onBlendModeChange: @escaping (String) -> Void = { _ in },
    onOpacityChange: @escaping (Int) -> Void = { _ in },
    onLibraryChange: @escaping (String) -> Void = { _ in },
    onAddToLibrary: @escaping () -> Void = {},
    onThumbSelect: @escaping (Int) -> Void = { _ in }
  ) {
    self.fillMode = fillMode
    self.fillModeOptions = fillModeOptions
    self.blendMode = blendMode
    self.blendModeOptions = blendModeOptions
    self.opacity = opacity
    self.libraryName = libraryName
    self.libraryOptions = libraryOptions
    self.thumbnails = thumbnails
    self.selectedThumbIndex = selectedThumbIndex
    self.image = image
    self.onChooseImage = onChooseImage
    self.onModeChange = onModeChange
    self.onClose = onClose
    self.onFillModeChange = onFillModeChange
    self.onBlendModeChange = onBlendModeChange
    self.onOpacityChange = onOpacityChange
    self.onLibraryChange = onLibraryChange
    self.onAddToLibrary = onAddToLibrary
    self.onThumbSelect = onThumbSelect
  }

  // Vertical rhythm from the Sketch master; the column is 248pt wide inset 20pt.
  private enum Layout {
    static let cardSize = CGSize(width: 288, height: 366)
    static let columnInset: CGFloat = 20
    static let headerTop: CGFloat = 16
    static let headerHeight: CGFloat = 26
    static let wellTop: CGFloat = 12
    static let wellHeight: CGFloat = 135
    static let fillRowTop: CGFloat = 11
    static let rowHeight: CGFloat = 22
    static let blendRowTop: CGFloat = 10
    static let separatorTop: CGFloat = 12
    static let libraryRowTop: CGFloat = 9
    static let thumbsTop: CGFloat = 10
    static let thumbSize: CGFloat = 40
    static let thumbGap: CGFloat = 10
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      header
        .frame(height: Layout.headerHeight)
        .padding(.top, Layout.headerTop)
      imageWell
        .padding(.top, Layout.wellTop)
      fillModeRow
        .frame(height: Layout.rowHeight)
        .padding(.top, Layout.fillRowTop)
      blendRow
        .frame(height: Layout.rowHeight)
        .padding(.top, Layout.blendRowTop)
      Rectangle()
        .fill(ds.colors.separator)
        .frame(height: 1)
        .padding(.top, Layout.separatorTop)
      libraryRow
        .frame(height: Layout.rowHeight)
        .padding(.top, Layout.libraryRowTop)
      thumbnailStrip
        .padding(.top, Layout.thumbsTop)
      Spacer(minLength: 0)
    }
    .padding(.horizontal, Layout.columnInset)
    .frame(width: Layout.cardSize.width, height: Layout.cardSize.height)
    .background(
      RoundedRectangle(cornerRadius: ds.radius.inspectorPopoverCornerRadius)
        .fill(ds.colors.surface)
    )
  }

  /// The floating-card drop shadow from the design (15% black, blur 30, y 8). The card
  /// itself doesn't bake it in — a presenting `NSPopover`/panel brings its own shadow —
  /// so standalone hosts (previews, galleries) apply this at the presentation layer.
  public static let popoverShadow = (
    color: Color.black.opacity(0.15), radius: CGFloat(15), y: CGFloat(8)
  )

  // MARK: - Header

  private var header: some View {
    FillEditorHeader(
      glyph: "square.3.layers.3d", selection: .image,
      onModeChange: onModeChange, onClose: onClose)
  }

  // MARK: - Image well

  private var imageWell: some View {
    ZStack {
      RoundedRectangle(cornerRadius: ds.radius.inspectorImageWellCornerRadius)
        .fill(ds.colors.inspectorFieldBackground)
      if let image = image {
        Image(inspectorImage: image)
          .resizable()
          .aspectRatio(contentMode: .fill)
          .frame(width: 248, height: Layout.wellHeight)
          .clipShape(
            RoundedRectangle(cornerRadius: ds.radius.inspectorImageWellCornerRadius))
      } else {
        CheckerboardPattern(columns: 5, rows: 3, cellSize: 12)
          .offset(y: -3.5)
      }
      Button(action: onChooseImage) {
        Text("Choose Image…")
          .font(.system(size: 11.5, weight: .semibold))
          .foregroundStyle(Color.white)
          .frame(width: 130, height: 27)
          .background(Capsule().fill(Self.chooseButtonFill))
      }
      .buttonStyle(.plain)
    }
    .frame(height: Layout.wellHeight)
  }

  /// Dark translucent capsule behind "Choose Image…" — sits on arbitrary imagery, so it
  /// is a fixed dark glass tone rather than an adaptive token.
  private static let chooseButtonFill = Color(
    red: 58 / 255, green: 58 / 255, blue: 60 / 255
  ).opacity(0.8)

  // MARK: - Rows

  private var fillModeRow: some View {
    InspectorDropdown(
      selection: Binding(get: { fillMode }, set: { onFillModeChange($0) }),
      options: fillModeOptions
    )
  }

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

  private var libraryRow: some View {
    HStack(spacing: Layout.thumbGap) {
      InspectorDropdown(
        icon: "globe",
        selection: Binding(get: { libraryName }, set: { onLibraryChange($0) }),
        options: libraryOptions
      )
      .frame(width: 218)
      Button(action: onAddToLibrary) {
        Image(systemName: "plus.circle")
          .font(.system(size: 13))
          .foregroundStyle(ds.colors.textSecondary)
          .frame(width: 16)
      }
      .buttonStyle(.plain)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  // MARK: - Thumbnails

  private var thumbnailStrip: some View {
    HStack(spacing: Layout.thumbGap) {
      ForEach(Array(thumbnails.enumerated()), id: \.offset) { index, thumb in
        thumbnailCell(thumb, isSelected: index == selectedThumbIndex)
          .onTapGesture { onThumbSelect(index) }
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func thumbnailCell(_ thumb: InspectorImage, isSelected: Bool) -> some View {
    let shape = RoundedRectangle(cornerRadius: ds.radius.inspectorThumbnailCornerRadius)
    return Image(inspectorImage: thumb)
      .resizable()
      .aspectRatio(contentMode: .fill)
      .frame(width: Layout.thumbSize, height: Layout.thumbSize)
      .clipShape(shape)
      .overlay(
        shape.strokeBorder(
          isSelected ? ds.colors.accent : ds.colors.border,
          lineWidth: isSelected ? 2 : 1)
      )
      .contentShape(shape)
  }
}

// MARK: - Checkerboard placeholder

/// The dark checkerboard motif used as the empty-image placeholder: `cellSize` squares in
/// a `columns`×`rows` grid, filled on the (row+column)-even cells.
struct CheckerboardPattern: View {
  let columns: Int
  let rows: Int
  let cellSize: CGFloat

  var body: some View {
    Canvas { context, _ in
      for row in 0..<rows {
        for column in 0..<columns where (row + column) % 2 == 0 {
          let cell = CGRect(
            x: CGFloat(column) * cellSize,
            y: CGFloat(row) * cellSize,
            width: cellSize,
            height: cellSize)
          context.fill(Path(cell), with: .color(Self.squareColor))
        }
      }
    }
    .frame(width: CGFloat(columns) * cellSize, height: CGFloat(rows) * cellSize)
  }

  /// Fixed dark neutral from the design; reads as "transparency" iconography on any fill.
  static let squareColor = Color(red: 46 / 255, green: 46 / 255, blue: 48 / 255)
}

// MARK: - Fixtures

/// Static placeholder content shared by the `#Preview` below and the snapshot test, so
/// the two can't drift apart.
public enum FillEditorImageFixtures {
  /// Five 40pt thumbnails: a checkerboard placeholder followed by four solid swatches.
  @MainActor public static func thumbnails() -> [InspectorImage] {
    [checkerboardThumbnail()] + [
      CGColor(srgbRed: 74 / 255, green: 74 / 255, blue: 76 / 255, alpha: 1),
      CGColor(srgbRed: 200 / 255, green: 200 / 255, blue: 202 / 255, alpha: 1),
      CGColor(srgbRed: 48 / 255, green: 48 / 255, blue: 50 / 255, alpha: 1),
      CGColor(srgbRed: 216 / 255, green: 207 / 255, blue: 210 / 255, alpha: 1),
    ].map(solidThumbnail(_:))
  }

  private static func solidThumbnail(_ color: CGColor) -> InspectorImage {
    InspectorImage.drawn(size: CGSize(width: 40, height: 40)) { context, rect in
      context.setFillColor(color)
      context.fill(rect)
    }
  }

  /// Light checkerboard swatch: 8pt cells inset 4pt on a near-white ground.
  private static func checkerboardThumbnail() -> InspectorImage {
    InspectorImage.drawn(size: CGSize(width: 40, height: 40)) { context, rect in
      context.setFillColor(CGColor(srgbRed: 242 / 255, green: 242 / 255, blue: 242 / 255, alpha: 1))
      context.fill(rect)
      context.setFillColor(CGColor(srgbRed: 46 / 255, green: 46 / 255, blue: 48 / 255, alpha: 1))
      for row in 0..<4 {
        for column in 0..<4 where (row + column) % 2 == 0 {
          context.fill(
            CGRect(x: 4 + CGFloat(column) * 8, y: 4 + CGFloat(row) * 8, width: 8, height: 8))
        }
      }
    }
  }
}

#Preview {
  FillEditorImage(
    fillMode: "Fill",
    blendMode: "Normal",
    opacity: 100,
    libraryName: "Global Images",
    thumbnails: FillEditorImageFixtures.thumbnails(),
    selectedThumbIndex: 0
  )
  .compositingGroup()
  .shadow(
    color: FillEditorImage.popoverShadow.color,
    radius: FillEditorImage.popoverShadow.radius,
    y: FillEditorImage.popoverShadow.y)
  .padding(40)
}
