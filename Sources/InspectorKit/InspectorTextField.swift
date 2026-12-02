import DesignSystem
import SwiftUI

/// A custom text field styled to match the inspector's pill aesthetic.
/// Supports a label, placeholder, optional inline icon, and active focus styling.
public struct InspectorTextField: View {
  let label: String
  let placeholder: String
  let icon: String?
  @Binding var value: String

  @Environment(\.design) var ds
  @FocusState private var isFocused: Bool

  public init(
    label: String,
    placeholder: String = "",
    icon: String? = nil,
    value: Binding<String>
  ) {
    self.label = label
    self.placeholder = placeholder
    self.icon = icon
    self._value = value
  }

  public var body: some View {
    HStack(spacing: ds.spacing.sm) {
      if !label.isEmpty {
        Text(label)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textSecondary)
          .frame(width: 70, alignment: .leading)
      }

      HStack(spacing: ds.spacing.xs) {
        if let icon = icon {
          Image(systemName: icon)
            .font(.system(size: 9))
            .foregroundStyle(ds.colors.textTertiary)
        }

        TextField(placeholder, text: $value)
          .textFieldStyle(.plain)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textPrimary)
          .focused($isFocused)
      }
      .padding(.horizontal, ds.spacing.inspectorFieldHorizontalPadding)
      .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
      .background(
        RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
          .fill(ds.colors.inspectorFieldBackground)
      )
      .overlay(
        RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
          .strokeBorder(
            isFocused ? ds.colors.accent : Color.clear,
            lineWidth: isFocused ? 1.5 : 0.0
          )
      )
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var textVal = "http://127.0.0.1:8188"
    var body: some View {
      VStack(spacing: 12) {
        InspectorTextField(
          label: "Server URL",
          placeholder: "http://...",
          icon: "network",
          value: $textVal
        )
      }
      .padding()
      .frame(width: 280)
    }
  }
  return PreviewContainer()
}
