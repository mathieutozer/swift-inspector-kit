#if canImport(AppKit)
  import AppKit
#endif
import DesignSystem
import SwiftUI

/// A searchable grid of preset choices — the content of an ``InspectorPickerField``'s
/// popover (`InspectorGridPicker` master in the design file).
///
/// One grid serves every preset choice: image cells (shots, poses, materials,
/// backdrops), swatch cells (colours) and icon cells (light, time of day, weather,
/// lens). The search field takes focus as soon as the grid is in a window, so the user
/// can type to filter straight away; the arrow keys move a highlight through the grid,
/// Return picks it and Escape cancels. Left and right move the highlight rather than
/// the caret — Option- and Command-arrows still edit the query.
///
/// The grid keeps the height of its largest layout so far, so filtering doesn't
/// shrink the popover under the pointer; beyond `maxGridHeight` it scrolls.
///
/// With `searchEdge` `.bottom` (a card that popped up above its field) the rows run the
/// other way — footer, grid, filter, search — so the search still lies over the field.
/// The grid keeps its reading order, and the arrows treat the search as the row below it.
public struct InspectorGridPicker<ID: Hashable>: View {
  private let items: [InspectorPickerItem<ID>]
  private let selection: ID?
  private let searchPrompt: String
  private let categories: [String]
  private let allowsNone: Bool
  private let width: CGFloat
  private let maxGridHeight: CGFloat
  private let imageAspectRatio: CGFloat
  private let fixedColumns: Int?
  private let customTitle: String
  private let customIcon: String?
  private let footnote: String?
  private let freeText: InspectorPickerFreeText?
  private let searchEdge: VerticalEdge
  private let onPick: (ID?) -> Void
  private let onCustom: (() -> Void)?
  private let onCancel: () -> Void

  @Environment(\.design) private var ds
  @State private var query = ""
  @State private var category: String?
  @State private var highlighted: ID?
  @State private var gridHeight: CGFloat = 0

  /// - Parameters:
  ///   - items: The choices, in grid order.
  ///   - selection: The current value, drawn selected and highlighted first.
  ///   - searchPrompt: Placeholder of the search field ("Search colours").
  ///   - categories: Filter segments shown above the grid, after "All". Items match a
  ///     segment by their `category`. Empty hides the filter.
  ///   - allowsNone: Shows a "None" button in the footer that picks `nil`.
  ///   - width: Width of the search field and grid; the column count follows from it.
  ///   - maxGridHeight: Beyond this the grid scrolls.
  ///   - imageAspectRatio: Width over height of image cells: 4:3 by default; pass the
  ///     images' own (2:3 for portraits, 1 for squares) so they show whole.
  ///   - columns: Cells a row whatever the width; `nil` fits as many as the cells' minimum
  ///     width allows.
  ///   - footnote: A quiet hint under the grid ("Or type any angle…"); `nil` for none.
  ///   - freeText: When the query matches nothing, the grid gives way to this one row,
  ///     which hands the typed text on; `nil` shows "No matches" instead.
  ///   - searchEdge: Where the search field goes: `.top` (the default) above the grid,
  ///     `.bottom` below it, with the filter and footer reversed around the grid too.
  ///   - onPick: Called with the picked item's id, or `nil` for "None".
  ///   - onCustom: Shows a "Custom…" button in the footer that calls this.
  ///   - customTitle: The footer button's title for `onCustom` ("New Item…").
  ///   - customIcon: Its SF Symbol; `nil` for none.
  ///   - onCancel: Called when the user presses Escape.
  public init(
    items: [InspectorPickerItem<ID>],
    selection: ID?,
    searchPrompt: String = "Search",
    categories: [String] = [],
    allowsNone: Bool = false,
    width: CGFloat,
    maxGridHeight: CGFloat = 300,
    imageAspectRatio: CGFloat = 4.0 / 3.0,
    columns: Int? = nil,
    footnote: String? = nil,
    freeText: InspectorPickerFreeText? = nil,
    searchEdge: VerticalEdge = .top,
    onPick: @escaping (ID?) -> Void,
    onCustom: (() -> Void)? = nil,
    customTitle: String = "Custom…",
    customIcon: String? = "pencil.line",
    onCancel: @escaping () -> Void = {}
  ) {
    self.items = items
    self.selection = selection
    self.searchPrompt = searchPrompt
    self.categories = categories
    self.allowsNone = allowsNone
    self.width = width
    self.maxGridHeight = maxGridHeight
    self.imageAspectRatio = imageAspectRatio
    self.fixedColumns = columns
    self.customTitle = customTitle
    self.customIcon = customIcon
    self.footnote = footnote
    self.freeText = freeText
    self.searchEdge = searchEdge
    self.onPick = onPick
    self.onCustom = onCustom
    self.onCancel = onCancel
    self._highlighted = State(initialValue: selection)
  }

  private var metrics: PickerCellMetrics {
    PickerCellMetrics(items.first?.visual ?? .swatch(.clear))
  }

  private var columns: Int {
    InspectorGridNavigation.columns(
      fixed: fixedColumns, fitting: width, minimumWidth: metrics.minimumWidth,
      spacing: metrics.spacing)
  }

  private var cellWidth: CGFloat {
    let columns = CGFloat(columns)
    return ((width - metrics.spacing * (columns - 1)) / columns).rounded(.down)
  }

  private var visibleItems: [InspectorPickerItem<ID>] {
    items.filter { item in
      (category == nil || item.category == category)
        && InspectorPickerSearch.matches(query, title: item.title, keywords: item.keywords)
    }
  }

  /// The typed text the free-text row offers, when it shows: the query matches nothing.
  private var freeTextQuery: String? {
    guard freeText != nil else { return nil }
    return InspectorPickerFreeText.offered(for: query, matchCount: visibleItems.count)
  }

  public var body: some View {
    ScrollViewReader { scroller in
      VStack(alignment: .leading, spacing: 8) {
        if searchEdge == .top {
          search(scroller)
          if !categories.isEmpty { filter }
          gridOrFreeText
          footnoteView
          if hasFooter { footer }
        } else {
          if hasFooter { footer }
          footnoteView
          gridOrFreeText
          if !categories.isEmpty { filter }
          search(scroller)
        }
      }
      .frame(width: width)
    }
    .onChange(of: query) { rehighlight() }
    .onChange(of: category) { rehighlight() }
  }

  private var hasFooter: Bool { allowsNone || onCustom != nil }

  private func search(_ scroller: ScrollViewProxy) -> some View {
    InspectorPickerSearchField(text: $query, prompt: searchPrompt) { command in
      handle(command, scroller: scroller)
    }
  }

  // MARK: - Size

  /// The picker's height once laid out, worked out from the items before it is: the
  /// search field (`fieldHeight` tall), the filter, the grid up to `maxGridHeight` and the
  /// footer. The pop-out uses it to choose whether to open above or below its field.
  func estimatedHeight(fieldHeight: CGFloat) -> CGFloat {
    let rows = (items.count + columns - 1) / columns
    let cellHeight: CGFloat =
      switch items.first?.visual ?? .swatch(.clear) {
      case .image:
        InspectorPickerCell<ID>.imageHeight(width: cellWidth, aspectRatio: imageAspectRatio)
          + 3 + 13
      case .swatch: 30 + 3 + 11
      case .icon: 40 + 3 + 11
      }
    let gridContent = rows == 0 ? 0 : CGFloat(rows) * cellHeight + CGFloat(rows - 1) * 8 + 4
    var height = fieldHeight + 8 + min(gridContent, maxGridHeight)
    if !categories.isEmpty { height += 22 + 8 }
    if hasFooter { height += 8 + Self.footerHeight }
    return height
  }

  /// The footer's buttons with its 4pt of padding off the separator.
  private static var footerHeight: CGFloat { 24 }

  // MARK: - Filter

  private var filter: some View {
    InspectorSegmentControl(
      selection: Binding(get: { category ?? "" }, set: { category = $0.isEmpty ? nil : $0 }),
      options: [""] + categories
    ) { option in
      Text(option.isEmpty ? "All" : option)
        .font(ds.typography.inspectorText.weight(.medium))
    }
    .frame(height: 22)
  }

  // MARK: - Grid

  private var grid: some View {
    let visible = visibleItems
    let rows = stride(from: 0, to: visible.count, by: columns).map {
      Array(visible[$0..<min($0 + columns, visible.count)])
    }
    return ScrollView(.vertical) {
      VStack(alignment: .leading, spacing: 8) {
        ForEach(rows.indices, id: \.self) { row in
          HStack(alignment: .top, spacing: metrics.spacing) {
            ForEach(rows[row]) { item in
              cell(item)
            }
          }
        }
      }
      .padding(.vertical, 2)
      .frame(width: width, alignment: .leading)
      .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
        // Grow to the tallest layout seen and stay there, so the popover doesn't
        // shrink under the pointer as the query narrows the grid.
        gridHeight = max(gridHeight, height)
      }
    }
    .scrollIndicators(.automatic)
    .frame(height: min(gridHeight, maxGridHeight))
    .overlay {
      if visible.isEmpty {
        Text("No matches")
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textTertiary)
      }
    }
  }

  private func cell(_ item: InspectorPickerItem<ID>) -> some View {
    let isSelected = item.id == selection
    let isHighlighted = item.id == highlighted
    return Button {
      onPick(item.id)
    } label: {
      InspectorPickerCell(
        item: item, isSelected: isSelected, width: cellWidth, imageAspectRatio: imageAspectRatio)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .fill(isHighlighted ? ds.colors.accent.opacity(0.12) : Color.clear)
            .padding(-2)
        )
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .onHover { hovering in
      if hovering { highlighted = item.id }
    }
    .accessibilityLabel(item.title)
    .accessibilityValue(item.badge?.title ?? "")
    .accessibilityAddTraits(isSelected ? .isSelected : [])
    .id(item.id)
  }

  // MARK: - Free text

  /// The grid, or, when the query matches nothing and the host offers it, the free-text row.
  @ViewBuilder private var gridOrFreeText: some View {
    if let freeText, let text = freeTextQuery {
      freeTextRow(freeText, text: text)
    } else {
      grid
    }
  }

  /// The host's quiet hint beside the grid, on the side away from the search field.
  @ViewBuilder private var footnoteView: some View {
    if let footnote {
      Text(footnote)
        .font(.system(size: 10))
        .foregroundStyle(ds.colors.textTertiary)
        .lineLimit(2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
  }

  /// The one row shown when nothing matches: it stays highlighted, so Return picks it.
  private func freeTextRow(_ freeText: InspectorPickerFreeText, text: String) -> some View {
    Button {
      freeText.onPick(text)
    } label: {
      HStack(spacing: 8) {
        Color.clear
          .inspectorWell(.tile(3), classic: ds.colors.inspectorFieldBackground)
          .frame(width: 40, height: 30)
          .overlay(
            Image(systemName: freeText.systemImage)
              .font(.system(size: 13))
              .foregroundStyle(ds.colors.textSecondary)
          )
        VStack(alignment: .leading, spacing: 1) {
          Text(freeText.title(text))
            .font(ds.typography.inspectorText.weight(.medium))
            .foregroundStyle(ds.colors.textPrimary)
            .lineLimit(1)
            .truncationMode(.middle)
          if !freeText.detail.isEmpty {
            Text(freeText.detail)
              .font(.system(size: 10))
              .foregroundStyle(ds.colors.textTertiary)
              .lineLimit(1)
          }
        }
        Spacer(minLength: 0)
      }
      .padding(5)
      .background(
        RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
          .fill(ds.colors.accent.opacity(0.12))
      )
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(freeText.title(text))
    .accessibilityIdentifier("inspectorGridPicker.freeText")
  }

  // MARK: - Footer

  private var footer: some View {
    HStack(spacing: ds.spacing.xs) {
      if allowsNone {
        InspectorButton("None") { onPick(nil) }
      }
      Spacer(minLength: 0)
      if let onCustom {
        InspectorButton(customTitle, icon: customIcon, action: onCustom)
      }
    }
    .padding(searchEdge == .top ? .top : .bottom, 4)
    .overlay(alignment: searchEdge == .top ? .top : .bottom) {
      Rectangle()
        .fill(ds.colors.separator)
        .frame(height: 1)
    }
  }

  // MARK: - Keyboard

  private func handle(_ command: InspectorPickerCommand, scroller: ScrollViewProxy) -> Bool {
    let visible = visibleItems
    switch command {
    case .move(let direction):
      let index = highlighted.flatMap { id in visible.firstIndex { $0.id == id } }
      guard
        let next = InspectorGridNavigation.move(
          from: index, direction, count: visible.count, columns: columns,
          searchEdge: searchEdge)
      else {
        // Back to the search below the grid: nothing highlighted.
        highlighted = nil
        return true
      }
      highlighted = visible[next].id
      scroller.scrollTo(visible[next].id)
      return true
    case .submit:
      if let freeText, let text = freeTextQuery {
        freeText.onPick(text)
      } else if let highlighted, visible.contains(where: { $0.id == highlighted }) {
        onPick(highlighted)
      } else if visible.count == 1 {
        onPick(visible[0].id)
      }
      return true
    case .cancel:
      onCancel()
      return true
    }
  }

  /// After the query or filter changes, highlight the first match so Return picks it;
  /// with the query cleared, go back to the current selection.
  private func rehighlight() {
    highlighted = Self.rehighlightTarget(
      query: query, selection: selection, visible: visibleItems.map(\.id),
      searchEdge: searchEdge)
  }

  /// What ``rehighlight()`` highlights. With the query cleared and nothing selected, a
  /// grid whose search is below it (a card that popped up) highlights nothing, as when
  /// it opened, so ↑ from the search enters the row next to it rather than the top row.
  static func rehighlightTarget(
    query: String, selection: ID?, visible: [ID], searchEdge: VerticalEdge
  ) -> ID? {
    if query.isEmpty, let selection, visible.contains(selection) { return selection }
    if query.isEmpty, searchEdge == .bottom { return nil }
    return visible.first
  }
}

// MARK: - Cells

/// Cell sizing per visual kind, from the `Picker Cell` masters: 44pt swatches, 68pt
/// image and icon cells.
struct PickerCellMetrics {
  let minimumWidth: CGFloat
  let spacing: CGFloat

  init(_ visual: InspectorPickerVisual) {
    switch visual {
    case .image: (minimumWidth, spacing) = (68, 6)
    case .swatch: (minimumWidth, spacing) = (42, 4)
    case .icon: (minimumWidth, spacing) = (60, 6)
    }
  }
}

/// One cell of the grid: the visual over a one-line title. Selection draws the accent
/// — a ring around a swatch, an outline around a thumbnail, a filled tile behind an
/// icon — and an accent, semibold title.
struct InspectorPickerCell<ID: Hashable>: View {
  let item: InspectorPickerItem<ID>
  let isSelected: Bool
  let width: CGFloat
  var imageAspectRatio: CGFloat = 4.0 / 3.0

  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style

  /// An image cell's height at `width` for an aspect ratio of width over height.
  static func imageHeight(width: CGFloat, aspectRatio: CGFloat) -> CGFloat {
    (width / aspectRatio).rounded()
  }

  var body: some View {
    VStack(spacing: 3) {
      visual
      Text(item.title)
        .font(.system(size: titleSize, weight: isSelected ? .semibold : .regular))
        .foregroundStyle(isSelected ? ds.colors.accent : ds.colors.textPrimary)
        .lineLimit(1)
        .truncationMode(.tail)
        .frame(maxWidth: .infinity)
    }
    .frame(width: width)
  }

  private var titleSize: CGFloat {
    if case .image = item.visual { return 10 }
    return 9
  }

  @ViewBuilder
  private var visual: some View {
    switch item.visual {
    case .image(let image):
      let shape = RoundedRectangle(cornerRadius: 3)
      Color.clear
        .frame(
          width: width,
          height: Self.imageHeight(width: width, aspectRatio: imageAspectRatio))
        .background(ds.colors.inspectorFieldBackground)
        .overlay {
          if let image {
            Image(inspectorImage: image)
              .resizable()
              .scaledToFill()
          }
        }
        .clipShape(shape)
        .overlay(
          shape.strokeBorder(
            isSelected ? ds.colors.accent : Color.primary.opacity(0.1),
            lineWidth: isSelected ? 2 : 0.5)
        )
        .shadow(
          color: style.isFluid && isSelected
            ? ds.colors.accent.opacity(0.6 * InspectorFluid.glow) : .clear,
          radius: 5 * InspectorFluid.glow)
        .overlay(alignment: .topLeading) {
          if let badge = item.badge {
            InspectorPickerBadgeView(badge: badge).padding(3)
          }
        }
    case .swatch(let color):
      ZStack {
        if isSelected {
          Circle().strokeBorder(ds.colors.accent, lineWidth: 1.5)
        }
        Circle()
          .fill(color)
          .overlay(Circle().strokeBorder(Color.black.opacity(0.08), lineWidth: 1))
          .frame(width: 22, height: 22)
      }
      .frame(width: 30, height: 30)
    case .icon(let systemName):
      Color.clear
        .inspectorChoice(
          .tile(ds.radius.inspectorFieldCornerRadius), isOn: isSelected,
          classic: isSelected ? ds.colors.accent : ds.colors.inspectorFieldBackground)
        .frame(width: width, height: 40)
        .overlay(
          Image(systemName: systemName)
            .font(.system(size: 14))
            .foregroundStyle(isSelected ? Color.white : ds.colors.textSecondary)
        )
    }
  }
}

// MARK: - Search field

/// A key the search field forwards to the grid instead of editing the query.
enum InspectorPickerCommand {
  case move(InspectorGridNavigation.Direction)
  case submit
  case cancel
}

/// The popover's search field: the same 22pt pill as the ``InspectorPickerField`` it
/// opens over, with a magnifier and the prompt. It takes focus on appearing and hands
/// arrows, Return and Escape to `onCommand`.
struct InspectorPickerSearchField: View {
  @Binding var text: String
  let prompt: String
  let onCommand: (InspectorPickerCommand) -> Bool

  @Environment(\.design) private var ds

  var body: some View {
    HStack(spacing: 4) {
      Image(systemName: "magnifyingglass")
        .font(.system(size: 9, weight: .medium))
        .foregroundStyle(ds.colors.textTertiary)
      field
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .frame(height: ds.spacing.inspectorFieldContentMinHeight + 2 * ds.spacing.inspectorFieldVerticalPadding)
    .padding(.horizontal, ds.spacing.inspectorFieldHorizontalPadding)
    .inspectorWell(classic: ds.colors.inspectorFieldBackground)
  }

  @ViewBuilder
  private var field: some View {
    #if os(macOS)
      SearchTextField(
        text: $text, prompt: prompt, fontSize: 10 * ds.typography.scale, onCommand: onCommand)
    #else
      KeyboardSearchField(text: $text, prompt: prompt, onCommand: onCommand)
        .font(ds.typography.inspectorText)
    #endif
  }
}

#if os(macOS)
  /// An `NSTextField` rather than a SwiftUI `TextField`, because the field editor's
  /// `doCommandBy` is the one place that reliably sees the arrow keys before they move
  /// the caret, and because it can make itself first responder the moment it lands in
  /// the popover's window.
  private struct SearchTextField: NSViewRepresentable {
    @Binding var text: String
    let prompt: String
    let fontSize: CGFloat
    let onCommand: (InspectorPickerCommand) -> Bool

    func makeNSView(context: Context) -> AutofocusTextField {
      let field = AutofocusTextField()
      field.isBordered = false
      field.isBezeled = false
      field.drawsBackground = false
      field.focusRingType = .none
      field.usesSingleLineMode = true
      field.lineBreakMode = .byClipping
      field.cell?.isScrollable = true
      field.delegate = context.coordinator
      field.setContentHuggingPriority(.defaultLow, for: .horizontal)
      field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
      return field
    }

    func updateNSView(_ field: AutofocusTextField, context: Context) {
      context.coordinator.parent = self
      let font = NSFont.systemFont(ofSize: fontSize)
      if field.font != font { field.font = font }
      if field.stringValue != text { field.stringValue = text }
      if field.placeholderAttributedString?.string != prompt {
        field.placeholderAttributedString = NSAttributedString(
          string: prompt,
          attributes: [.font: font, .foregroundColor: NSColor.tertiaryLabelColor])
      }
    }

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    final class Coordinator: NSObject, NSTextFieldDelegate {
      var parent: SearchTextField

      init(parent: SearchTextField) { self.parent = parent }

      func controlTextDidChange(_ notification: Notification) {
        guard let field = notification.object as? NSTextField else { return }
        parent.text = field.stringValue
      }

      func control(
        _ control: NSControl, textView: NSTextView, doCommandBy selector: Selector
      ) -> Bool {
        let command: InspectorPickerCommand
        switch selector {
        case #selector(NSResponder.moveUp(_:)): command = .move(.up)
        case #selector(NSResponder.moveDown(_:)): command = .move(.down)
        case #selector(NSResponder.moveLeft(_:)): command = .move(.left)
        case #selector(NSResponder.moveRight(_:)): command = .move(.right)
        case #selector(NSResponder.insertNewline(_:)): command = .submit
        case #selector(NSResponder.cancelOperation(_:)): command = .cancel
        default: return false
        }
        return parent.onCommand(command)
      }
    }
  }

  /// Takes keyboard focus as soon as it's in a window, so typing filters at once.
  private final class AutofocusTextField: NSTextField {
    override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      guard let window else { return }
      window.makeFirstResponder(self)
    }
  }
#else
  /// iOS: a plain `TextField` focused on appear, with hardware-keyboard arrows.
  private struct KeyboardSearchField: View {
    @Binding var text: String
    let prompt: String
    let onCommand: (InspectorPickerCommand) -> Bool
    @FocusState private var isFocused: Bool

    var body: some View {
      TextField(prompt, text: $text)
        .textFieldStyle(.plain)
        .focused($isFocused)
        .onSubmit { _ = onCommand(.submit) }
        .onKeyPress(.upArrow) { onCommand(.move(.up)) ? .handled : .ignored }
        .onKeyPress(.downArrow) { onCommand(.move(.down)) ? .handled : .ignored }
        .onKeyPress(.leftArrow) { onCommand(.move(.left)) ? .handled : .ignored }
        .onKeyPress(.rightArrow) { onCommand(.move(.right)) ? .handled : .ignored }
        .onKeyPress(.escape) { onCommand(.cancel) ? .handled : .ignored }
        .onAppear { isFocused = true }
    }
  }
#endif

/// An item's badge: a dark capsule with a symbol and a word, legible on any photo.
struct InspectorPickerBadgeView: View {
  let badge: InspectorPickerBadge

  var body: some View {
    HStack(spacing: 2) {
      Image(systemName: badge.systemImage)
        .font(.system(size: 7, weight: .bold))
      Text(badge.title)
        .font(.system(size: 8, weight: .semibold))
    }
    .foregroundStyle(Color.white)
    .padding(.horizontal, 4)
    .padding(.vertical, 1.5)
    .background(Capsule().fill(Color.black.opacity(0.6)))
    .accessibilityElement(children: .combine)
  }
}
