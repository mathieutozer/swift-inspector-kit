import DesignSystem
import SwiftUI

/// Subsection header for within-pane group labels (e.g. "Lighting", "Climate"),
/// with an optional trailing view.
///
/// Pass the trailing control as a view — e.g. ``InspectorPlusButton`` for a plain
/// add action, or ``InspectorPlusMenu`` for an add-menu:
///
/// ```swift
/// SubsectionHeader("Effects") { InspectorPlusButton { addEffect() } }
/// SubsectionHeader("Workflows") { InspectorPlusMenu(options: names) { add($0) } }
/// ```
///
/// There is deliberately no `action:` convenience overload. A void-returning
/// closure next to a `@ViewBuilder` one lets Swift silently bind a trailing
/// closure to the action overload and *discard* the view you meant to show
/// (surfacing only as a "result of initializer is unused" warning). With a single
/// `@ViewBuilder` trailing closure, a view renders and a stray void closure is a
/// loud compile error instead.
public struct SubsectionHeader: View {
  private enum ActionType {
    case none
    case custom(AnyView)
  }

  let title: String
  private let actionType: ActionType
  @Environment(\.design) var ds

  public init(_ title: String) {
    self.title = title
    self.actionType = .none
  }

  public init<T: View>(_ title: String, @ViewBuilder trailingView: () -> T) {
    self.title = title
    self.actionType = .custom(AnyView(trailingView()))
  }

  public var body: some View {
    HStack(alignment: .center) {
      if InspectorMetrics.isTouch {
        // Above the section's card, as an inset-grouped list's header.
        Text(title.uppercased())
          .font(ds.typography.inspectorSectionTitle)
          .foregroundStyle(ds.colors.textSecondary)
      } else {
        InspectorLabel(title)
      }

      switch actionType {
      case .none:
        EmptyView()
      case .custom(let view):
        Spacer()
        view
      }
    }
    .padding(.top, InspectorMetrics.isTouch ? ds.spacing.sm : 0)
    .padding(.horizontal, InspectorMetrics.isTouch ? ds.spacing.xs : 0)
  }
}

#Preview {
  VStack(spacing: 16) {
    SubsectionHeader("Lighting Details")

    SubsectionHeader("Effects") {
      InspectorPlusButton {
        print("Add effect tapped")
      }
    }

    SubsectionHeader("Workflows") {
      InspectorPlusMenu(options: ["Option 1", "Option 2"]) { _ in }
    }
  }
  .padding()
  .frame(width: 280)
}
