import DesignSystem
import SwiftUI

/// One circle in an `EngineCirclePicker`: a gradient disc with a short monogram (or an SF
/// Symbol), named in its tooltip. An `image` replaces the gradient, under the monogram.
public struct EngineCircleItem: Identifiable, Equatable {
  public let id: String
  /// One to three letters, e.g. "Z", "QI", "NB2". Ignored when `symbol` is set.
  public var monogram: String
  /// An SF Symbol drawn instead of the monogram.
  public var symbol: String?
  /// The disc's gradient, top-leading to bottom-trailing.
  public var colors: [Color]
  /// The monogram / symbol colour.
  public var foreground: Color
  /// Fills the disc in place of the gradient (e.g. the last image this engine made), under a
  /// white monogram; hovering dims it further. Nil keeps the gradient disc.
  public var image: InspectorImage?
  /// Shows a small cloud badge while hovered.
  public var isCloud: Bool
  /// Why the engine can't run, or nil. Shows an orange dot and is appended to the tooltip.
  public var warning: String?
  /// The tooltip, e.g. "Z-Image · app" or "Nano Banana · cloud".
  public var help: String

  public init(
    id: String,
    monogram: String,
    symbol: String? = nil,
    colors: [Color],
    foreground: Color = .white,
    image: InspectorImage? = nil,
    isCloud: Bool = false,
    warning: String? = nil,
    help: String
  ) {
    self.id = id
    self.monogram = monogram
    self.symbol = symbol
    self.colors = colors
    self.foreground = foreground
    self.image = image
    self.isCloud = isCloud
    self.warning = warning
    self.help = help
  }
}

/// A wrapping row of 32pt engine circles with a ring on the selected one, optionally ending in a
/// dashed "+" circle (e.g. "Choose cloud models…").
///
/// ```swift
/// EngineCirclePicker(selection: $engine, items: engines, onAdd: { showsModelPicker = true })
/// ```
public struct EngineCirclePicker: View {
  @Binding var selection: String
  let items: [EngineCircleItem]
  let addHelp: String
  let onAdd: (() -> Void)?

  /// Creates the picker. `onAdd` adds the trailing dashed "+" circle, with `addHelp` as its
  /// tooltip.
  public init(
    selection: Binding<String>,
    items: [EngineCircleItem],
    addHelp: String = "Add…",
    onAdd: (() -> Void)? = nil
  ) {
    self._selection = selection
    self.items = items
    self.addHelp = addHelp
    self.onAdd = onAdd
  }

  public var body: some View {
    EngineCircleFlowLayout(spacing: 6) {
      ForEach(items) { item in
        EngineCircleButton(item: item, isSelected: item.id == selection) {
          selection = item.id
        }
      }
      if let onAdd {
        EngineCircleAddButton(help: addHelp, action: onAdd)
      }
    }
  }
}

// MARK: - Circles

/// One engine circle on its own, not selectable — e.g. to label a row in a model list.
public struct EngineCircleDisc: View {
  let item: EngineCircleItem
  let diameter: CGFloat

  /// Creates the disc for `item`.
  public init(item: EngineCircleItem, diameter: CGFloat = 32) {
    self.item = item
    self.diameter = diameter
  }

  public var body: some View {
    EngineCircleFace(item: item, diameter: diameter, isHovered: false)
      .accessibilityHidden(true)
  }
}

/// A circle's face: the monogram over the gradient, or over the item's image filling the disc —
/// darkened a little (more while hovered) and the monogram shadowed so it reads on any image.
private struct EngineCircleFace: View {
  let item: EngineCircleItem
  let diameter: CGFloat
  let isHovered: Bool

  var body: some View {
    Circle()
      .fill(
        LinearGradient(colors: item.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
      )
      .overlay {
        if let image = item.image {
          Image(inspectorImage: image)
            .resizable()
            .scaledToFill()
            .overlay(Color.black.opacity(isHovered ? 0.4 : 0.2))
            .animation(.easeOut(duration: 0.12), value: isHovered)
        }
      }
      .clipShape(Circle())
      .overlay(Circle().strokeBorder(Color.black.opacity(0.08), lineWidth: 1))
      .overlay {
        if item.image == nil {
          label(foreground: item.foreground)
        } else {
          label(foreground: .white)
            .shadow(color: .black.opacity(0.6), radius: 1.5)
        }
      }
      .frame(width: diameter, height: diameter)
  }

  @ViewBuilder private func label(foreground: Color) -> some View {
    if let symbol = item.symbol {
      Image(systemName: symbol)
        .font(.system(size: diameter * 0.4, weight: .semibold))
        .foregroundStyle(foreground)
    } else {
      Text(item.monogram)
        .font(.system(size: diameter * 0.3, weight: .heavy))
        .foregroundStyle(foreground)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.horizontal, 2)
    }
  }
}

private enum EngineCircleMetrics {
  static let diameter: CGFloat = 32
  static let ringGap: CGFloat = 2
  static let ringWidth: CGFloat = 2
  static let badgeSize: CGFloat = 14
  static let dotSize: CGFloat = 10
}

private struct EngineCircleButton: View {
  let item: EngineCircleItem
  let isSelected: Bool
  let action: () -> Void

  @Environment(\.design) var ds
  @State private var isHovered = false

  var body: some View {
    Button(action: action) {
      disc
        .overlay(alignment: .bottomTrailing) { cloudBadge }
        .overlay(alignment: .topTrailing) { warningDot }
        .padding(EngineCircleMetrics.ringGap + EngineCircleMetrics.ringWidth)
        .overlay {
          if isSelected {
            Circle().strokeBorder(ds.colors.accent, lineWidth: EngineCircleMetrics.ringWidth)
          }
        }
        .contentShape(Circle())
    }
    .buttonStyle(.plain)
    .onHover { isHovered = $0 }
    .help(item.warning.map { "\(item.help) · \($0)" } ?? item.help)
    .accessibilityLabel(item.help)
    .accessibilityAddTraits(isSelected ? .isSelected : [])
  }

  private var disc: some View {
    EngineCircleFace(item: item, diameter: EngineCircleMetrics.diameter, isHovered: isHovered)
      .brightness(isHovered && item.image == nil ? 0.04 : 0)
  }

  @ViewBuilder private var cloudBadge: some View {
    if item.isCloud {
      Image(systemName: "cloud.fill")
        .font(.system(size: 7, weight: .bold))
        .foregroundStyle(ds.colors.textSecondary)
        .frame(width: EngineCircleMetrics.badgeSize, height: EngineCircleMetrics.badgeSize)
        .background(Circle().fill(ds.colors.background))
        .offset(x: 3, y: 3)
        .opacity(isHovered ? 1 : 0)
        .animation(.easeOut(duration: 0.12), value: isHovered)
    }
  }

  @ViewBuilder private var warningDot: some View {
    if item.warning != nil {
      Circle()
        .fill(ds.colors.warning)
        .frame(width: EngineCircleMetrics.dotSize, height: EngineCircleMetrics.dotSize)
        .overlay(Circle().strokeBorder(ds.colors.background, lineWidth: 2))
        .offset(x: 1, y: -1)
    }
  }
}

private struct EngineCircleAddButton: View {
  let help: String
  let action: () -> Void

  @Environment(\.design) var ds
  @State private var isHovered = false

  var body: some View {
    Button(action: action) {
      Image(systemName: "plus")
        .font(.system(size: 12, weight: .semibold))
        .foregroundStyle(isHovered ? ds.colors.textPrimary : ds.colors.textSecondary)
        .frame(width: EngineCircleMetrics.diameter, height: EngineCircleMetrics.diameter)
        .overlay(
          Circle().strokeBorder(
            isHovered ? ds.colors.textSecondary : ds.colors.border,
            style: StrokeStyle(lineWidth: 1.5, dash: [3, 2.5])))
        .padding(EngineCircleMetrics.ringGap + EngineCircleMetrics.ringWidth)
        .contentShape(Circle())
    }
    .buttonStyle(.plain)
    .onHover { isHovered = $0 }
    .help(help)
    .accessibilityLabel(help)
  }
}

// MARK: - Layout

/// Lays its subviews out left to right, wrapping onto new rows when the width runs out.
private struct EngineCircleFlowLayout: Layout {
  let spacing: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
    let width = rows.map(\.width).max() ?? 0
    let height = rows.map(\.height).reduce(0, +) + spacing * CGFloat(max(rows.count - 1, 0))
    return CGSize(width: width, height: height)
  }

  func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    var y = bounds.minY
    for row in arrange(width: bounds.width, subviews: subviews) {
      var x = bounds.minX
      for index in row.indices {
        let size = subviews[index].sizeThatFits(.unspecified)
        subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
        x += size.width + spacing
      }
      y += row.height + spacing
    }
  }

  private struct Row {
    var indices: [Int] = []
    var width: CGFloat = 0
    var height: CGFloat = 0
  }

  private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
    var rows: [Row] = []
    var row = Row()
    for index in subviews.indices {
      let size = subviews[index].sizeThatFits(.unspecified)
      let needed = row.indices.isEmpty ? size.width : row.width + spacing + size.width
      if needed > width, !row.indices.isEmpty {
        rows.append(row)
        row = Row()
      }
      row.width = row.indices.isEmpty ? size.width : row.width + spacing + size.width
      row.height = max(row.height, size.height)
      row.indices.append(index)
    }
    if !row.indices.isEmpty { rows.append(row) }
    return rows
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var engine = "z-image"

    /// Stands in for the last image an engine made: a sky over a hill.
    private let sampleImage = InspectorImage.drawn(size: CGSize(width: 64, height: 64)) {
      context, rect in
      context.setFillColor(CGColor(red: 0.55, green: 0.75, blue: 0.95, alpha: 1))
      context.fill(rect)
      context.setFillColor(CGColor(red: 0.3, green: 0.6, blue: 0.3, alpha: 1))
      context.fillEllipse(in: CGRect(x: -16, y: 36, width: 96, height: 64))
    }

    var body: some View {
      EngineCirclePicker(
        selection: $engine,
        items: [
          EngineCircleItem(
            id: "z-image", monogram: "Z", colors: [.indigo, .blue], help: "Z-Image · app"),
          EngineCircleItem(
            id: "qwen", monogram: "QI", colors: [.pink, .red], help: "Qwen Illustration · app"),
          EngineCircleItem(
            id: "gl", monogram: "GL", colors: [.blue, .indigo], image: sampleImage,
            help: "Glow · app"),
          EngineCircleItem(
            id: "tof", monogram: "TOF", colors: [.gray, .black],
            warning: "can't run yet: TwoWaySwitch is missing", help: "TOF · app"),
          EngineCircleItem(
            id: "camera", monogram: "", symbol: "video.fill", colors: [.gray, .black],
            help: "Camera Move · app"),
          EngineCircleItem(
            id: "nano", monogram: "NB", colors: [.yellow, .orange], foreground: .black,
            isCloud: true, help: "Nano Banana · cloud"),
        ],
        addHelp: "Choose cloud models…",
        onAdd: {}
      )
      .padding()
      .frame(width: 300)
    }
  }
  return PreviewContainer()
}
