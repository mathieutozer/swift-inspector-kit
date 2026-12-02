import DesignSystem
import SwiftUI
#if canImport(AppKit)
  import AppKit
#endif

/// A tag-like chip view, supporting custom trailing/icons and native menus for inline changes.
///
/// Icon can be placed on leading or trailing edge via `iconPosition`. Defaults to `.trailing`
/// to preserve existing behavior. For flavor / introspection chips where the glyph is semantic,
/// use `.leading` so the icon reads as a prefix.
public struct InspectorChip: View {
  public enum IconPosition {
    case leading
    case trailing
  }

  let label: String
  let iconName: String?
  let iconPosition: IconPosition
  let options: [String]?
  let onSelect: ((String) -> Void)?

  @State private var controller = InspectorMenuController()
  @Environment(\.design) var ds

  public init(
    _ label: String,
    icon: String? = "chevron.down",
    iconPosition: IconPosition = .trailing,
    options: [String]? = nil,
    onSelect: ((String) -> Void)? = nil
  ) {
    self.label = label
    self.iconName = icon
    self.iconPosition = iconPosition
    self.options = options
    self.onSelect = onSelect
  }

  public var body: some View {
    Button {
      if let options = options, let onSelect = onSelect {
        controller.present(options: options, selected: label, onSelect: onSelect)
      }
    } label: {
      HStack(spacing: ds.spacing.xs) {
        if iconPosition == .leading, let iconName = iconName {
          Image(systemName: iconName)
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(ds.colors.textSecondary)
        }

        Text(label)
          .font(ds.typography.inspectorText.weight(.medium))
          .foregroundStyle(ds.colors.textPrimary)
          .lineLimit(1)

        if iconPosition == .trailing, let iconName = iconName {
          Image(systemName: iconName)
            .font(.system(size: 8, weight: .bold))
            .foregroundStyle(ds.colors.textSecondary)
        }
      }
      .padding(.horizontal, ds.spacing.xs)
      .padding(.vertical, 2)
      .background(
        RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
          .fill(ds.colors.inspectorFieldBackground)
      )
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .background(
      Group {
        if options != nil {
          InspectorMenuAnchor(controller: controller)
        }
      }
    )
  }
}

#Preview {
  VStack(alignment: .leading, spacing: 12) {
    InspectorChip("Watercolor Wash", options: ["Watercolor Wash", "Ink Details", "Pencil Outline"]) { selected in
      print("Selected: \(selected)")
    }

    HStack(spacing: 8) {
      InspectorChip("Inciting Incident", icon: "bolt.fill", iconPosition: .leading)
      InspectorChip("Exposition", icon: "book.fill")
    }

    InspectorChip("Introspection", icon: "brain.head.profile", iconPosition: .leading)
  }
  .padding()
}
