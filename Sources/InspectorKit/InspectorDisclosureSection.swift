import DesignSystem
import SwiftUI

/// A collapsible inspector section with the same title as a static section.
/// The entire heading toggles the disclosure, including the trailing chevron.
public struct InspectorDisclosureSection<Content: View>: View {
  private let title: String
  private let expansion: Binding<Bool>?
  private let toggleIdentifier: String?
  private let content: () -> Content
  @State private var localExpansion = false
  @Environment(\.design) private var ds

  public init(
    _ title: String, isExpanded: Binding<Bool>? = nil, toggleIdentifier: String? = nil,
    @ViewBuilder content: @escaping () -> Content
  ) {
    self.title = title
    self.expansion = isExpanded
    self.toggleIdentifier = toggleIdentifier
    self.content = content
  }

  private var expanded: Binding<Bool> { expansion ?? $localExpansion }

  public var body: some View {
    if InspectorMetrics.isTouch {
      DisclosureGroup(title, isExpanded: expanded, content: content)
    } else {
      VStack(alignment: .leading, spacing: ds.spacing.xs) {
        if let toggleIdentifier {
          header.accessibilityIdentifier(toggleIdentifier)
        } else {
          header
        }
        if expanded.wrappedValue { content() }
      }
    }
  }

  private var header: some View {
    Button {
      withAnimation(.snappy) { expanded.wrappedValue.toggle() }
    } label: {
      InspectorSection(
        title,
        headerActions: {
          Image(systemName: expanded.wrappedValue ? "chevron.down" : "chevron.right")
            .imageScale(.small)
            .frame(width: 22, height: 22)
        }
      ) { EmptyView() }
      .contentShape(.rect)
    }
    .buttonStyle(.plain)
    .accessibilityLabel(title)
    .accessibilityValue(expanded.wrappedValue ? "Expanded" : "Collapsed")
    .help((expanded.wrappedValue ? "Collapse " : "Expand ") + title)
  }
}
