import DesignSystem
import SwiftUI

extension View {
  /// Lets this tile be dragged onto a sibling in the same `scope` to reorder them. The tile a
  /// drag is over gets an accent ring; dropping calls `onMove(moved, target)` with the dragged
  /// item's id and this item's id — apply it with `InspectorReorder.move(_:onto:in:)`.
  ///
  /// ```swift
  /// ForEach(tiles) { tile in
  ///   Tile(tile)
  ///     .inspectorReorderable(id: tile.id, scope: "references") { moved, target in
  ///       order = InspectorReorder.move(moved, onto: target, in: order)
  ///     }
  /// }
  /// ```
  public func inspectorReorderable(
    id: String, scope: String, onMove: @escaping (_ moved: String, _ target: String) -> Void
  ) -> some View {
    modifier(InspectorReorderableModifier(id: id, scope: scope, onMove: onMove))
  }
}

/// Reordering by dropping one item onto another.
public enum InspectorReorder {
  /// `order` with `moved` taking `target`'s place: after it when moving forward, before it when
  /// moving back — so every position, the first and the last included, can be reached. Items
  /// not in `order` leave it unchanged.
  public static func move(_ moved: String, onto target: String, in order: [String]) -> [String] {
    guard moved != target, let from = order.firstIndex(of: moved),
      let to = order.firstIndex(of: target)
    else { return order }
    var result = order
    result.remove(at: from)
    // After removal, `to` is the target's index when moving back and one past it when moving
    // forward — exactly the insertion point either way.
    result.insert(moved, at: to)
    return result
  }

  /// The drag payload for an item, scoped so drags don't cross between lists.
  static func payload(scope: String, id: String) -> String { "inspector-reorder:\(scope):\(id)" }

  /// The dragged item's id, if `payload` is a reorder drag from `scope`.
  static func movedID(from payload: String, scope: String) -> String? {
    let prefix = "inspector-reorder:\(scope):"
    guard payload.hasPrefix(prefix) else { return nil }
    return String(payload.dropFirst(prefix.count))
  }
}

private struct InspectorReorderableModifier: ViewModifier {
  let id: String
  let scope: String
  let onMove: (String, String) -> Void

  @State private var isTargeted = false
  @Environment(\.design) private var ds

  func body(content: Content) -> some View {
    content
      .draggable(InspectorReorder.payload(scope: scope, id: id)) {
        content.opacity(0.85)
      }
      .dropDestination(for: String.self) { items, _ in
        guard let moved = items.first.flatMap({ InspectorReorder.movedID(from: $0, scope: scope) }),
          moved != id
        else { return false }
        onMove(moved, id)
        return true
      } isTargeted: { isTargeted = $0 }
      .overlay {
        if isTargeted {
          RoundedRectangle(cornerRadius: ds.radius.sm)
            .strokeBorder(ds.colors.accent, lineWidth: 2)
            .allowsHitTesting(false)
        }
      }
  }
}

#Preview {
  struct Demo: View {
    @State private var order = ["A", "B", "C", "D"]
    var body: some View {
      HStack(spacing: 8) {
        ForEach(order, id: \.self) { item in
          Text(item)
            .frame(width: 44, height: 44)
            .background(RoundedRectangle(cornerRadius: 6).fill(Color.gray.opacity(0.2)))
            .inspectorReorderable(id: item, scope: "demo") { moved, target in
              order = InspectorReorder.move(moved, onto: target, in: order)
            }
        }
      }
      .padding()
    }
  }
  return Demo()
}
