import DesignSystem
import SwiftUI

/// The last tile of a References strip: a dashed 58pt "+" that opens a menu of things to add.
/// Sized to line up with `ReferenceTile`.
///
/// ```swift
/// ReferenceAddTile {
///   Button("Mr. Lockwood · Bible") { add(lockwood) }
///   Divider()
///   Button("Choose File…") { showImporter = true }
/// }
/// ```
public struct ReferenceAddTile<MenuContent: View>: View {
  let title: String
  let subtitle: String?
  let isHighlighted: Bool
  let help: String
  let menu: MenuContent

  @Environment(\.design) var ds

  /// Creates the tile. `isHighlighted` draws it in the accent colour (e.g. while something is
  /// dragged over the strip).
  public init(
    title: String = "Add",
    subtitle: String? = "or drop",
    isHighlighted: Bool = false,
    help: String = "Add a reference",
    @ViewBuilder menu: () -> MenuContent
  ) {
    self.title = title
    self.subtitle = subtitle
    self.isHighlighted = isHighlighted
    self.help = help
    self.menu = menu()
  }

  static var side: CGFloat { 58 }

  public var body: some View {
    VStack(spacing: 3) {
      Menu {
        menu
      } label: {
        ReferenceAddTileLabel(isHighlighted: isHighlighted)
      }
      .menuStyle(.button)
      .buttonStyle(.plain)
      .menuIndicator(.hidden)
      .fixedSize()
      .help(help)

      Text(title)
        .font(ds.typography.caption2)
        .foregroundStyle(ds.colors.textSecondary)
        .lineLimit(1)
        .frame(width: Self.side + 6)
      if let subtitle {
        Text(subtitle)
          .font(ds.typography.caption2)
          .foregroundStyle(ds.colors.textTertiary)
          .lineLimit(1)
          .frame(width: Self.side + 6)
      }
    }
  }
}

/// The dashed 58pt "+" square shared by `ReferenceAddTile` and `ReferenceAddButtonTile`.
struct ReferenceAddTileLabel: View {
  let isHighlighted: Bool

  @Environment(\.design) var ds

  var body: some View {
    Image(systemName: "plus")
      .font(.system(size: 16, weight: .medium))
      .foregroundStyle(isHighlighted ? ds.colors.accent : ds.colors.textSecondary)
      .frame(width: ReferenceAddTile<EmptyView>.side, height: ReferenceAddTile<EmptyView>.side)
      .background(
        RoundedRectangle(cornerRadius: ds.radius.sm)
          .fill(isHighlighted ? ds.colors.accent.opacity(0.1) : Color.clear)
      )
      .overlay(
        RoundedRectangle(cornerRadius: ds.radius.sm)
          .strokeBorder(
            isHighlighted ? ds.colors.accent : ds.colors.border,
            style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
      )
      .contentShape(Rectangle())
  }
}

/// Like `ReferenceAddTile`, but a plain button that runs `action` when clicked (e.g. opens a
/// picker) instead of showing a menu. Same look and size.
public struct ReferenceAddButtonTile: View {
  let title: String
  let subtitle: String?
  let isHighlighted: Bool
  let help: String
  let action: () -> Void

  @Environment(\.design) var ds

  /// Creates the tile. `isHighlighted` draws it in the accent colour (e.g. while something is
  /// dragged over the strip).
  public init(
    title: String = "Add",
    subtitle: String? = "or drop",
    isHighlighted: Bool = false,
    help: String = "Add a reference",
    action: @escaping () -> Void
  ) {
    self.title = title
    self.subtitle = subtitle
    self.isHighlighted = isHighlighted
    self.help = help
    self.action = action
  }

  public var body: some View {
    VStack(spacing: 3) {
      Button(action: action) {
        ReferenceAddTileLabel(isHighlighted: isHighlighted)
      }
      .buttonStyle(.plain)
      .fixedSize()
      .help(help)

      Text(title)
        .font(ds.typography.caption2)
        .foregroundStyle(ds.colors.textSecondary)
        .lineLimit(1)
        .frame(width: ReferenceAddTile<EmptyView>.side + 6)
      if let subtitle {
        Text(subtitle)
          .font(ds.typography.caption2)
          .foregroundStyle(ds.colors.textTertiary)
          .lineLimit(1)
          .frame(width: ReferenceAddTile<EmptyView>.side + 6)
      }
    }
  }
}

#Preview {
  HStack(alignment: .top, spacing: 10) {
    ReferenceAddTile {
      Button("Mr. Lockwood · Bible") {}
      Divider()
      Button("Choose File…") {}
    }
    ReferenceAddTile(isHighlighted: true) {
      Button("Choose File…") {}
    }
  }
  .padding()
}

#Preview("Button tile") {
  HStack(alignment: .top, spacing: 10) {
    ReferenceAddButtonTile {}
    ReferenceAddButtonTile(isHighlighted: true, help: "Opens a picker") {}
  }
  .padding()
}
