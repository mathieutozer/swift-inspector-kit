import SwiftUI

/// What a picker cell shows above its title. A grid shows one kind of cell, so
/// all the items of a picker should use the same case: the first item decides the
/// cell size.
public enum InspectorPickerVisual {
  /// A thumbnail filling a 4:3 cell — shots, poses, materials, backdrops. `nil`
  /// shows an empty well while the host loads the image.
  case image(InspectorImage?)
  /// A colour disc — eye, hair and skin colours.
  case swatch(Color)
  /// An SF Symbol on a tile — light, time of day, weather, lens.
  case icon(String)
}

/// One choice in an ``InspectorPickerField`` or ``InspectorGridPicker``.
///
/// The picker is generic over `ID`, the value the host stores: a preset enum, a
/// database id, a string.
public struct InspectorPickerItem<ID: Hashable>: Identifiable {
  public var id: ID
  public var title: String
  public var visual: InspectorPickerVisual
  /// Extra words the search matches besides the title ("brown" for "Hazel").
  public var keywords: [String]
  /// The filter segment the item belongs to, when the picker has `categories`.
  public var category: String?
  /// A small label over an image cell's top-leading corner ("✓ Taken"); `nil` for none.
  public var badge: InspectorPickerBadge?

  public init(
    id: ID,
    title: String,
    visual: InspectorPickerVisual,
    keywords: [String] = [],
    category: String? = nil,
    badge: InspectorPickerBadge? = nil
  ) {
    self.id = id
    self.title = title
    self.visual = visual
    self.keywords = keywords
    self.category = category
    self.badge = badge
  }
}

/// A small dark capsule over an image cell's top-leading corner (the design's Overlay
/// Badge): an SF Symbol and a word, such as a checkmark and "Taken".
public struct InspectorPickerBadge: Equatable {
  public var title: String
  public var systemImage: String

  public init(_ title: String, systemImage: String) {
    self.title = title
    self.systemImage = systemImage
  }
}

/// What a picker offers when the query matches nothing: one row that turns the typed
/// text into a new value ("Take \"behind the counter\""), picked by a click or Return.
public struct InspectorPickerFreeText {
  /// The row's title for the trimmed query.
  public var title: (String) -> String
  /// The quieter line under the title; empty for none.
  public var detail: String
  /// The row's SF Symbol.
  public var systemImage: String
  /// Called with the trimmed query.
  public var onPick: (String) -> Void

  public init(
    title: @escaping (String) -> String,
    detail: String = "",
    systemImage: String = "plus",
    onPick: @escaping (String) -> Void
  ) {
    self.title = title
    self.detail = detail
    self.systemImage = systemImage
    self.onPick = onPick
  }

  /// The text the row offers for `query` when `matchCount` items match it: the trimmed
  /// query, only when nothing matches and it isn't blank.
  static func offered(for query: String, matchCount: Int) -> String? {
    guard matchCount == 0 else { return nil }
    let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
    return text.isEmpty ? nil : text
  }
}

// MARK: - Search

/// Type-to-filter matching for picker items.
enum InspectorPickerSearch {
  /// Whether an item with `title` and `keywords` matches `query`: every word of the
  /// query must appear somewhere in the title or a keyword, ignoring case and
  /// diacritics. An empty query matches everything.
  static func matches(_ query: String, title: String, keywords: [String] = []) -> Bool {
    let words = query.split(whereSeparator: \.isWhitespace)
    guard !words.isEmpty else { return true }
    let haystack = ([title] + keywords).joined(separator: " ")
    return words.allSatisfy {
      haystack.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
  }
}

// MARK: - Keyboard navigation

/// Arrow-key movement of the highlight through a grid laid out row by row.
enum InspectorGridNavigation {
  enum Direction {
    case left, right, up, down
  }

  /// The index the highlight moves to from `index` in a grid of `count` items laid
  /// out in rows of `columns`.
  ///
  /// With nothing highlighted any arrow lands on the first item. Left and right run
  /// through the rows like reading order and stop at the ends. Up stops on the top
  /// row; down from the row above a short last row lands on its last item, so every
  /// item is reachable by arrows alone.
  ///
  /// With the search field below the grid (`searchEdge` `.bottom`, a card that popped
  /// up), the search counts as a row under the last one: up from it — nothing
  /// highlighted — enters the last row at its first item, and down from the last row
  /// returns to it, which is `nil`. `nil` also means an empty grid.
  static func move(
    from index: Int?, _ direction: Direction, count: Int, columns: Int,
    searchEdge: VerticalEdge = .top
  ) -> Int? {
    guard count > 0 else { return nil }
    let columns = max(1, columns)
    let lastRow = (count - 1) / columns
    guard let index, index >= 0, index < count else {
      guard searchEdge == .bottom else { return 0 }
      switch direction {
      case .up: return lastRow * columns
      case .down: return nil
      case .left, .right: return 0
      }
    }
    if searchEdge == .bottom, direction == .down, index / columns == lastRow { return nil }
    switch direction {
    case .left:
      return max(0, index - 1)
    case .right:
      return min(count - 1, index + 1)
    case .up:
      return index - columns >= 0 ? index - columns : index
    case .down:
      if index + columns < count { return index + columns }
      return index / columns < lastRow ? count - 1 : index
    }
  }

  /// How many cells of at least `minimumWidth` fit across `width` with `spacing`
  /// between them — never fewer than one.
  static func columns(fitting width: CGFloat, minimumWidth: CGFloat, spacing: CGFloat) -> Int {
    max(1, Int((width + spacing) / (minimumWidth + spacing)))
  }

  /// `fixed` cells a row when the host gives a count (never fewer than one), else as many as
  /// fit, as ``columns(fitting:minimumWidth:spacing:)``.
  static func columns(
    fixed: Int?, fitting width: CGFloat, minimumWidth: CGFloat, spacing: CGFloat
  ) -> Int {
    if let fixed { return max(1, fixed) }
    return columns(fitting: width, minimumWidth: minimumWidth, spacing: spacing)
  }
}
