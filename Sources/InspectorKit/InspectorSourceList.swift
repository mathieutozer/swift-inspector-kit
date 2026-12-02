import DesignSystem
import SwiftUI

/// One collapsible, selectable group of rows in an `InspectorSourceList`.
public struct InspectorSourceGroup<Item: Identifiable>: Identifiable {
  public let id: String
  public let title: String
  public let items: [Item]

  public init(id: String, title: String, items: [Item]) {
    self.id = id
    self.title = title
    self.items = items
  }
}

/// A macOS-sidebar-style outline: named, independently-collapsible groups of selectable rows.
/// Generic over any `Identifiable` item type and its row content, so it composes with whatever
/// data the caller has (e.g. a merged style library). Owns disclosure/collapse state and
/// hover/selection row styling; does NOT own search or filtering — compose those above this view.
/// A group with zero items is hidden entirely (the caller is expected to have already filtered
/// `groups`/`items` before passing them in).
public struct InspectorSourceList<Item: Identifiable, RowContent: View>: View {
  let groups: [InspectorSourceGroup<Item>]
  @Binding var selection: Item.ID?
  let rowContent: (Item) -> RowContent

  @State private var collapsedGroupIDs: Set<String> = []
  @State private var hoveredItemID: Item.ID?
  @Environment(\.design) var ds

  public init(
    groups: [InspectorSourceGroup<Item>], selection: Binding<Item.ID?>,
    @ViewBuilder rowContent: @escaping (Item) -> RowContent
  ) {
    self.groups = groups
    self._selection = selection
    self.rowContent = rowContent
  }

  public var body: some View {
    ScrollView {
      LazyVStack(alignment: .leading, spacing: 0) {
        ForEach(groups) { group in
          if !group.items.isEmpty {
            groupHeader(group)
            if !collapsedGroupIDs.contains(group.id) {
              ForEach(group.items) { item in
                row(item)
              }
            }
          }
        }
      }
    }
  }

  private func groupHeader(_ group: InspectorSourceGroup<Item>) -> some View {
    Button {
      if collapsedGroupIDs.contains(group.id) {
        collapsedGroupIDs.remove(group.id)
      } else {
        collapsedGroupIDs.insert(group.id)
      }
    } label: {
      HStack(spacing: 6) {
        Image(systemName: "chevron.down")
          .font(.system(size: 8, weight: .bold))
          .rotationEffect(.degrees(collapsedGroupIDs.contains(group.id) ? -90 : 0))
        Text(group.title.uppercased())
          .font(.system(size: 10, weight: .semibold))
          .tracking(0.4)
        Spacer()
        Text("\(group.items.count)")
          .font(.system(size: 9, weight: .medium))
      }
      .foregroundStyle(ds.colors.textTertiary)
      .padding(.horizontal, ds.spacing.sm)
      .padding(.top, ds.spacing.sm)
      .padding(.bottom, 4)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }

  private func row(_ item: Item) -> some View {
    let isSelected = selection == item.id
    return Button {
      selection = item.id
    } label: {
      rowContent(item)
        .padding(.horizontal, ds.spacing.sm)
        .padding(.leading, ds.spacing.md)
        .padding(.vertical, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
          isSelected
            ? ds.colors.selection : (hoveredItemID == item.id ? ds.colors.hover : Color.clear)
        )
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .onHover { isHovering in hoveredItemID = isHovering ? item.id : nil }
  }
}

#Preview {
  struct PreviewItem: Identifiable {
    let id: String
    let name: String
  }

  struct PreviewContainer: View {
    @State private var selection: String?
    let groups = [
      InspectorSourceGroup(
        id: "illustration", title: "Illustration",
        items: [
          PreviewItem(id: "1", name: "Whimsical Watercolor"),
          PreviewItem(id: "2", name: "Anime"),
        ]),
      InspectorSourceGroup(
        id: "painting", title: "Painting",
        items: [PreviewItem(id: "3", name: "Modern Impressionism")]),
    ]

    var body: some View {
      InspectorSourceList(groups: groups, selection: $selection) { item in
        Text(item.name).font(.system(size: 11))
      }
      .frame(width: 220, height: 200)
    }
  }
  return PreviewContainer()
}
