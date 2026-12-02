import DesignSystem
import SwiftUI

/// Reusable inspector row. Can be used as a container (HStack with spacing 8) or as a read-only label + value row.
public struct InspectorRow: View {
  private enum RowType {
    case custom(AnyView)
    case labelValue(label: String, value: String)
  }

  private let type: RowType
  @Environment(\.design) var ds

  public init<Content: View>(@ViewBuilder content: () -> Content) {
    self.type = .custom(AnyView(content()))
  }

  public init(label: String, value: String) {
    self.type = .labelValue(label: label, value: value)
  }

  public var body: some View {
    switch type {
    case .custom(let view):
      HStack(spacing: 8) {
        view
      }
      .frame(minHeight: InspectorMetrics.isTouch ? ds.spacing.inspectorRowMinHeight : nil)
      .contentShape(Rectangle())
    case .labelValue(let label, let value):
      HStack {
        Text(label)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
          .frame(width: InspectorMetrics.isTouch ? 96 : 70, alignment: .leading)
        Text(value)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textPrimary)
      }
    }
  }
}

#Preview {
  VStack(spacing: 12) {
    InspectorRow(label: "Dimensions", value: "1920 × 1080")
    
    InspectorRow {
      Text("Custom Left")
      Spacer()
      Text("Custom Right")
    }
  }
  .padding()
}


