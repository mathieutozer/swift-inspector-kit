import SwiftUI

/// Align a label and one or two values across independent inspector sections.
///
/// A single field spans both value columns.
/// Size from the available content width, after the host has applied its own inspector margins.
public struct InspectorColumns: Layout {
  public init() {}

  public static let gap: CGFloat = 8
  public static let minimumValueWidth: CGFloat = 248

  struct Tracks: Equatable {
    let label: CGFloat
    let value: CGFloat
    let pair: CGFloat

    init(width: CGFloat) {
      // Colour wells have a fixed hex field. Leave space for the whole percentage at the
      // narrow Mac width, reducing the label track consistently across *all* rows.
      let preferred = min(128, max(94, (width * 0.29).rounded()))
      label = min(width * 0.4, preferred, max(74, width - gap - minimumValueWidth))
      value = max(0, width - label - gap)
      pair = max(0, (value - gap) / 2)
    }
  }

  public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ())
    -> CGSize
  {
    let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? 330
    let cells = frames(width: width, subviews: subviews)
    return CGSize(width: width, height: cells.map(\.maxY).max() ?? 0)
  }

  public func placeSubviews(
    in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()
  ) {
    for (view, frame) in zip(subviews, frames(width: bounds.width, subviews: subviews)) {
      view.place(
        at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.midY),
        anchor: .leading, proposal: ProposedViewSize(width: frame.width, height: nil))
    }
  }

  private func frames(width: CGFloat, subviews: Subviews) -> [CGRect] {
    Self.frames(width: width, count: subviews.count) { index, available in
      subviews[index].sizeThatFits(.init(width: available, height: nil))
    }
  }

  /// Measure once at the normal track widths.
  ///
  /// Only remeasure if a control cannot fit.
  static func frames(width: CGFloat, count: Int, measure: (Int, CGFloat) -> CGSize) -> [CGRect] {
    let tracks = Tracks(width: width)
    let paired = count == 3
    var value = paired ? tracks.pair : tracks.value
    var label = tracks.label
    let indices = 0..<count
    var sizes = indices.map { measure($0, $0 == 0 ? label : value) }
    // Keep the controls mounted when they wrap so text focus and scrubs survive a resize.
    let stacked =
      (paired && value < 88)
      || indices.contains {
        sizes[$0].width > ($0 == 0 ? label : value) + 0.5
      }
    if stacked {
      label = width
      value = paired ? max(0, (width - gap) / 2) : width
      sizes = indices.map { measure($0, $0 == 0 ? label : value) }
    }
    // A pair of intrinsic-size controls can still be too wide below its label.
    // Place those fields (and any additional children) on separate lines.
    if count > 3 || count == 1
      || (paired && stacked
        && (value < 88 || sizes.dropFirst().contains { $0.width > value + 0.5 }))
    {
      var y: CGFloat = 0
      return indices.map { index in
        let height = measure(index, width).height
        defer { y += height + 4 }
        return CGRect(x: 0, y: y, width: width, height: height)
      }
    }
    let rowHeight = sizes.dropFirst().map(\.height).max() ?? 0
    let titleHeight = sizes.first?.height ?? 0
    let height = stacked ? rowHeight : max(rowHeight, titleHeight)
    return indices.map { i in
      if i == 0 {
        return CGRect(x: 0, y: 0, width: label, height: stacked ? titleHeight : height)
      }
      return CGRect(
        x: (stacked ? 0 : label + Self.gap) + CGFloat(i - 1) * (value + Self.gap),
        y: stacked ? titleHeight + 4 : 0, width: value, height: height)
    }
  }
}

/// One labelled control or a group of controls that should wrap as a unit.
public struct InspectorFieldRow<Field: View>: View {
  private let title: String
  private let minimumFieldWidth: CGFloat?
  private let field: Field

  public init(
    _ title: String, minimumFieldWidth: CGFloat? = nil, @ViewBuilder field: () -> Field
  ) {
    self.title = title
    self.minimumFieldWidth = minimumFieldWidth
    self.field = field()
  }

  public var body: some View {
    InspectorRow {
      InspectorColumns {
        InspectorLabel(title).fixedSize(horizontal: false, vertical: true)
        HStack(spacing: InspectorColumns.gap) { field }
          .frame(minWidth: minimumFieldWidth, maxWidth: .infinity, alignment: .leading)
      }
    }
  }
}
