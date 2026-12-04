import DesignSystem
import SwiftUI

/// An inspector row that picks one value from a searchable grid of presets
/// (`InspectorPickerField` master in the design file).
///
/// The row is a pill showing the current value — its thumbnail, swatch or icon and its
/// title. Clicking it pops out an ``InspectorGridPicker`` whose search field lands
/// exactly over the pill, fading in to full opacity, so the field seems to turn into
/// the search: type to filter, arrow keys to move, Return to pick, Escape or a click
/// elsewhere to dismiss.
///
/// The picker is generic over the value it stores, and the items decide the cells:
/// image cells for shots, poses, materials and backdrops, swatches for colours, icons
/// for light, time of day, weather and lens.
///
/// ```swift
/// InspectorPickerField(
///   "Eye colour",
///   selection: $eyeColour,
///   items: EyeColour.allCases.map {
///     InspectorPickerItem(id: $0, title: $0.title, visual: .swatch($0.color))
///   },
///   searchPrompt: "Search colours",
///   allowsNone: true)
/// ```
///
/// The card is always the pill's width plus a 10pt inset either side; the grid fits
/// as many columns as that allows, or the host's `columns`.
///
/// A host can draw its own field in place of the pill (a taller row with a picture and a
/// line about the value): the field stays in view and the card opens just below it at its
/// width, or above it when there's more room there. On macOS it floats in a borderless child
/// panel, so it isn't clipped by the inspector's scroll view. It opens downward, unless it
/// wouldn't fit below the pill and there's more room above: then it opens upward with
/// the search at the bottom, still over the pill. On iOS it's a popover, which picks
/// its own direction.
public struct InspectorPickerField<ID: Hashable>: View {
  private let label: String?
  @Binding private var selection: ID?
  private let items: [InspectorPickerItem<ID>]
  private let placeholder: String
  private let searchPrompt: String
  private let categories: [String]
  private let allowsNone: Bool
  private let onCustom: (() -> Void)?
  private let placeholderIcon: String?
  private let footnote: String?
  private let freeText: InspectorPickerFreeText?
  private let imageAspectRatio: CGFloat
  private let columns: Int?
  private let customTitle: String
  private let customIcon: String?
  /// The host's field in place of the pill; `nil` draws the pill.
  private let field: AnyView?

  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style
  @State private var pillWidth: CGFloat = 0
  #if os(macOS)
    @State private var presenter = InspectorPopoutPresenter()
  #else
    @State private var isPresented = false
  #endif

  /// Inset of the grid inside the popover card. The card sits this far up and left of
  /// the pill, so the search field covers the pill exactly.
  static var popoverInset: CGFloat { 10 }

  /// - Parameters:
  ///   - label: The row label in the 70pt leading column; `nil` for a bare pill.
  ///   - selection: The picked item's id; `nil` shows `placeholder`.
  ///   - items: The choices, in grid order.
  ///   - placeholder: Shown in the pill when nothing is picked.
  ///   - searchPrompt: Placeholder of the popover's search field.
  ///   - categories: Filter segments above the grid (after "All"), matched against
  ///     each item's `category`. Empty hides the filter.
  ///   - allowsNone: Adds a "None" footer button that sets the selection to `nil`.
  ///   - onCustom: Adds a "Custom…" footer button; the popover closes, then this runs.
  ///   - placeholderIcon: An SF Symbol shown in the accent colour where the thumbnail
  ///     goes while nothing is picked (a plus for an "Add…" field); `nil` for none.
  ///   - footnote: A quiet hint under the popover's grid; `nil` for none.
  ///   - freeText: The row offered when the query matches nothing; the popover closes,
  ///     then its `onPick` runs with the typed text.
  ///   - imageAspectRatio: Width over height of the grid's image cells (4:3 by default).
  ///   - columns: Cells a row in the grid; `nil` fits as many as the width allows.
  ///   - customTitle: The title of the footer button `onCustom` adds ("New Item…").
  ///   - customIcon: That button's SF Symbol; `nil` for none.
  public init(
    _ label: String? = nil,
    selection: Binding<ID?>,
    items: [InspectorPickerItem<ID>],
    placeholder: String = "None",
    searchPrompt: String = "Search",
    categories: [String] = [],
    allowsNone: Bool = false,
    onCustom: (() -> Void)? = nil,
    placeholderIcon: String? = nil,
    footnote: String? = nil,
    freeText: InspectorPickerFreeText? = nil,
    imageAspectRatio: CGFloat = 4.0 / 3.0,
    columns: Int? = nil,
    customTitle: String = "Custom…",
    customIcon: String? = "pencil.line"
  ) {
    self.init(
      label, selection: selection, items: items, placeholder: placeholder,
      searchPrompt: searchPrompt, categories: categories, allowsNone: allowsNone,
      onCustom: onCustom, placeholderIcon: placeholderIcon, footnote: footnote,
      freeText: freeText, imageAspectRatio: imageAspectRatio, columns: columns,
      customTitle: customTitle, customIcon: customIcon, field: nil)
  }

  /// A picker drawn as the host's `field` instead of the pill: clicking it opens the card
  /// just below it (above when there's more room there), as wide as the field, and the field
  /// stays in view. The parameters are as the pill's; there is no label column.
  public init<Field: View>(
    selection: Binding<ID?>,
    items: [InspectorPickerItem<ID>],
    searchPrompt: String = "Search",
    categories: [String] = [],
    allowsNone: Bool = false,
    onCustom: (() -> Void)? = nil,
    footnote: String? = nil,
    imageAspectRatio: CGFloat = 4.0 / 3.0,
    columns: Int? = nil,
    customTitle: String = "Custom…",
    customIcon: String? = "pencil.line",
    @ViewBuilder field: () -> Field
  ) {
    self.init(
      nil, selection: selection, items: items, placeholder: "", searchPrompt: searchPrompt,
      categories: categories, allowsNone: allowsNone, onCustom: onCustom, placeholderIcon: nil,
      footnote: footnote, freeText: nil, imageAspectRatio: imageAspectRatio, columns: columns,
      customTitle: customTitle, customIcon: customIcon, field: AnyView(field()))
  }

  private init(
    _ label: String?,
    selection: Binding<ID?>,
    items: [InspectorPickerItem<ID>],
    placeholder: String,
    searchPrompt: String,
    categories: [String],
    allowsNone: Bool,
    onCustom: (() -> Void)?,
    placeholderIcon: String?,
    footnote: String?,
    freeText: InspectorPickerFreeText?,
    imageAspectRatio: CGFloat,
    columns: Int?,
    customTitle: String,
    customIcon: String?,
    field: AnyView?
  ) {
    self.label = label
    self._selection = selection
    self.items = items
    self.placeholder = placeholder
    self.searchPrompt = searchPrompt
    self.categories = categories
    self.allowsNone = allowsNone
    self.onCustom = onCustom
    self.placeholderIcon = placeholderIcon
    self.footnote = footnote
    self.freeText = freeText
    self.imageAspectRatio = imageAspectRatio
    self.columns = columns
    self.customTitle = customTitle
    self.customIcon = customIcon
    self.field = field
  }

  /// A picker whose value is always set — no "None" button, and the placeholder only
  /// shows if `selection` isn't among `items`.
  public init(
    _ label: String? = nil,
    selection: Binding<ID>,
    items: [InspectorPickerItem<ID>],
    placeholder: String = "None",
    searchPrompt: String = "Search",
    categories: [String] = [],
    onCustom: (() -> Void)? = nil
  ) {
    self.init(
      label,
      selection: Binding(
        get: { selection.wrappedValue },
        set: { if let value = $0 { selection.wrappedValue = value } }),
      items: items,
      placeholder: placeholder,
      searchPrompt: searchPrompt,
      categories: categories,
      allowsNone: false,
      onCustom: onCustom)
  }

  private var selectedItem: InspectorPickerItem<ID>? {
    selection.flatMap { id in items.first { $0.id == id } }
  }

  /// The pill's width plus the inset either side, so the search field covers the pill
  /// exactly; a host's field's own width, the card sitting flush below it. The grid fits as
  /// many columns as that width allows, or the host's `columns`.
  private var cardWidth: CGFloat {
    max(field == nil ? pillWidth + 2 * Self.popoverInset : pillWidth, Self.minimumCardWidth)
  }

  /// The narrowest the card gets, however narrow the pill: room for the search field and a
  /// few cells a row, so a picker in a tight row doesn't open a one-column strip.
  static var minimumCardWidth: CGFloat { 220 }

  /// The gap between a host's field and the card below or above it.
  static var fieldGap: CGFloat { 8 }

  public var body: some View {
    if let field {
      Button(action: present) { field }
        .buttonStyle(.plain)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pillWidth = $0 }
        #if os(macOS)
          .background(InspectorPopoutAnchor(presenter: presenter, content: popoverCard))
        #else
          .popover(isPresented: $isPresented) {
            grid()
              .padding(Self.popoverInset)
              .presentationCompactAdaptation(.popover)
          }
        #endif
    } else {
      labeledPill
    }
  }

  private var labeledPill: some View {
    HStack(spacing: ds.spacing.sm) {
      if let label {
        Text(label)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
          .frame(width: 70, alignment: .leading)
      }
      pill
    }
  }

  // MARK: - Pill

  private var pill: some View {
    Button(action: present) {
      HStack(spacing: 6) {
        if let selectedItem {
          InspectorPickerPillVisual(visual: selectedItem.visual)
        } else if let placeholderIcon {
          Image(systemName: placeholderIcon)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(ds.colors.accent)
        }
        Text(selectedItem?.title ?? placeholder)
          .font(ds.typography.inspectorText)
          .foregroundStyle(selectedItem == nil ? ds.colors.textTertiary : ds.colors.textPrimary)
          .lineLimit(1)
          .frame(maxWidth: .infinity, alignment: .leading)
        Image(systemName: "chevron.down")
          .font(.system(size: 8, weight: .bold))
          .foregroundStyle(ds.colors.textTertiary)
      }
      .frame(height: ds.spacing.inspectorFieldContentMinHeight + 2 * ds.spacing.inspectorFieldVerticalPadding)
      .padding(.leading, leadingPadding)
      .padding(.trailing, ds.spacing.inspectorFieldHorizontalPadding)
      .inspectorWell(classic: ds.colors.inspectorFieldBackground)
      .contentShape(RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius))
    }
    .buttonStyle(.plain)
    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pillWidth = $0 }
    #if os(macOS)
      .background(InspectorPopoutAnchor(presenter: presenter, content: popoverCard))
    #else
      .popover(isPresented: $isPresented) {
        grid()
          .padding(Self.popoverInset)
          .presentationCompactAdaptation(.popover)
      }
    #endif
  }

  /// The thumbnail sits close to the pill's edge, the smaller visuals further in, as
  /// in the master.
  private var leadingPadding: CGFloat {
    switch selectedItem?.visual {
    case .image: 3
    case .swatch: 5
    case .icon: 7
    case nil: placeholderIcon == nil ? ds.spacing.inspectorFieldHorizontalPadding : 7
    }
  }

  // MARK: - Popover

  private func grid(searchEdge: VerticalEdge = .top) -> InspectorGridPicker<ID> {
    InspectorGridPicker(
      items: items,
      selection: selection,
      searchPrompt: searchPrompt,
      categories: categories,
      allowsNone: allowsNone,
      width: cardWidth - 2 * Self.popoverInset,
      imageAspectRatio: imageAspectRatio,
      columns: columns,
      footnote: footnote,
      freeText: freeText.map { freeText in
        var row = freeText
        row.onPick = { text in
          dismiss()
          freeText.onPick(text)
        }
        return row
      },
      searchEdge: searchEdge,
      onPick: { id in
        selection = id
        dismiss()
      },
      onCustom: onCustom.map { onCustom in
        {
          dismiss()
          onCustom()
        }
      },
      customTitle: customTitle,
      customIcon: customIcon,
      onCancel: dismiss)
  }

  #if os(macOS)
    /// The grid in its floating card, for the presenter's panel. The panel's window
    /// sits outside this view's environment, so the design system is passed along.
    private func popoverCard(_ direction: InspectorPopoutDirection) -> AnyView {
      AnyView(
        grid(searchEdge: direction.searchEdge)
          .padding(Self.popoverInset)
          .inspectorGlass(.card, classic: ds.colors.surface)
          .environment(\.design, ds)
          .environment(\.inspectorStyle, style)
      )
    }
  #endif

  private func present() {
    #if os(macOS)
      let fieldHeight =
        ds.spacing.inspectorFieldContentMinHeight + 2 * ds.spacing.inspectorFieldVerticalPadding
      presenter.style = style
      presenter.present(
        popoverCard, width: cardWidth,
        height: grid().estimatedHeight(fieldHeight: fieldHeight) + 2 * Self.popoverInset,
        inset: field == nil ? Self.popoverInset : Self.fieldGap, coversField: field == nil)
    #else
      isPresented = true
    #endif
  }

  private func dismiss() {
    #if os(macOS)
      presenter.dismiss(restoringFocus: true)
    #else
      isPresented = false
    #endif
  }
}

/// The pill's small leading visual: a 22×16 thumbnail, a 12pt swatch or an 11pt icon.
struct InspectorPickerPillVisual: View {
  let visual: InspectorPickerVisual
  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style

  var body: some View {
    switch visual {
    case .image(let image):
      ds.colors.textQuaternary
        .overlay {
          if let image {
            Image(inspectorImage: image)
              .resizable()
              .scaledToFill()
          }
        }
        .frame(width: 22, height: 16)
        // Fluid: concentric with the capsule pill it sits 3pt inside, so a capsule too.
        .clipShape(RoundedRectangle(cornerRadius: style.isFluid ? 8 : 2, style: .continuous))
    case .swatch(let color):
      Circle()
        .fill(color)
        .overlay(Circle().strokeBorder(Color.black.opacity(0.08), lineWidth: 1))
        .frame(width: 12, height: 12)
    case .icon(let systemName):
      Image(systemName: systemName)
        .font(.system(size: 10))
        .foregroundStyle(ds.colors.textSecondary)
        .frame(width: 11, height: 11)
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var eyes: String? = "Green"
    @State private var light = "Noon"

    private let colours: [(String, Color)] = [
      ("Dark brown", Color(red: 0.23, green: 0.14, blue: 0.09)),
      ("Brown", Color(red: 0.42, green: 0.26, blue: 0.15)),
      ("Amber", Color(red: 0.71, green: 0.47, blue: 0.17)),
      ("Hazel", Color(red: 0.56, green: 0.48, blue: 0.23)),
      ("Green", Color(red: 0.31, green: 0.48, blue: 0.30)),
      ("Grey", Color(red: 0.56, green: 0.58, blue: 0.61)),
      ("Blue", Color(red: 0.30, green: 0.50, blue: 0.70)),
    ]

    var body: some View {
      VStack(spacing: 8) {
        InspectorPickerField(
          "Eye colour",
          selection: $eyes,
          items: colours.map { InspectorPickerItem(id: $0.0, title: $0.0, visual: .swatch($0.1)) },
          searchPrompt: "Search colours",
          allowsNone: true,
          onCustom: {})
        InspectorPickerField(
          "Time of day",
          selection: $light,
          items: [
            ("Dawn", "sunrise"), ("Noon", "sun.max"), ("Golden hour", "sun.haze"),
            ("Dusk", "sunset"), ("Night", "moon.stars"),
          ].map { InspectorPickerItem(id: $0.0, title: $0.0, visual: .icon($0.1)) },
          searchPrompt: "Search times")
      }
      .padding()
      .frame(width: 320, height: 420, alignment: .top)
    }
  }
  return PreviewContainer()
}
