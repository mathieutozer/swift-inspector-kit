import DesignSystem
import SwiftUI

/// Section header for inspector groups, supporting optional trailing header actions.
public struct InspectorSection<Content: View>: View {
  let title: String
  let headerActions: AnyView?
  let content: Content
  @Environment(\.design) var ds

  public init(_ title: String, @ViewBuilder content: () -> Content) {
    self.title = title
    self.headerActions = nil
    self.content = content()
  }

  public init<H: View>(
    _ title: String,
    @ViewBuilder headerActions: () -> H,
    @ViewBuilder content: () -> Content
  ) {
    self.title = title
    self.headerActions = AnyView(headerActions())
    self.content = content()
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: ds.spacing.xs) {
      HStack {
        Text(title)
          .font(InspectorSectionTitle.font(ds))
          .foregroundStyle(ds.colors.textPrimary)
        if let headerActions = headerActions {
          Spacer()
          headerActions
        }
      }
      content
    }
  }
}

/// How an inspector section's title is set: 11pt semibold on macOS, one step above the row
/// labels (``InspectorLabel``), as the Pencil spec's section header draws it.
public enum InspectorSectionTitle {
  /// The title's font in `ds`.
  public static func font(_ ds: DesignSystem) -> Font {
    ds.typography.subheadline.weight(.semibold)
  }
}

#Preview {
  VStack(spacing: 16) {
    InspectorSection("Simple Section") {
      Text("Some content here")
    }
    
    InspectorSection("Section with Actions", headerActions: {
      Button {
        print("Plus tapped")
      } label: {
        Image(systemName: "plus")
      }
      .buttonStyle(.plain)
    }) {
      Text("Some other content here")
    }
  }
  .padding()
  .frame(width: 280)
}
