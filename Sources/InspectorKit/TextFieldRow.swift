import DesignSystem
import SwiftUI

/// Text field with label.
public struct TextFieldRow: View {
  let label: String
  @Binding var value: String
  @Environment(\.design) var ds

  public init(label: String, value: Binding<String>) {
    self.label = label
    self._value = value
  }

  public var body: some View {
    HStack {
      Text(label)
        .font(ds.typography.inspectorText)
        .foregroundStyle(ds.colors.textSecondary)
      Spacer()
      TextField("", text: $value)
        .font(ds.typography.inspectorText)
        .textFieldStyle(.roundedBorder)
        .frame(width: 80)
        .multilineTextAlignment(.trailing)
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var text = "Untitled"

    var body: some View {
      TextFieldRow(label: "Title", value: $text)
        .padding()
        .frame(width: 240)
    }
  }
  return PreviewContainer()
}
