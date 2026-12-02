import DesignSystem
import SwiftUI

/// A horizontally-scrolling row of toggleable tag chips (`InspectorToggleChip`) plus a trailing
/// free-text field that adds a brand-new tag value on Enter. For open-vocabulary, multi-select
/// facet pickers: existing values toggle on tap; typing a value that isn't already an option
/// calls `onAdd` and marks it selected. No delete affordance — removing a value from the
/// vocabulary entirely is out of scope; only selecting/deselecting existing ones and adding new
/// ones are supported.
public struct InspectorTagInput: View {
  let options: [String]
  @Binding var selection: Set<String>
  let placeholder: String
  let onAdd: (String) -> Void

  @State private var draftText: String = ""
  @Environment(\.design) var ds

  public init(
    options: [String], selection: Binding<Set<String>>, placeholder: String = "+ add…",
    onAdd: @escaping (String) -> Void
  ) {
    self.options = options
    self._selection = selection
    self.placeholder = placeholder
    self.onAdd = onAdd
  }

  public var body: some View {
    HStack(spacing: ds.spacing.xs) {
      ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: ds.spacing.xs) {
          ForEach(options, id: \.self) { option in
            InspectorToggleChip(option, isSelected: selection.contains(option)) {
              if selection.contains(option) {
                selection.remove(option)
              } else {
                selection.insert(option)
              }
            }
          }
        }
      }

      TextField(placeholder, text: $draftText)
        .textFieldStyle(.plain)
        .font(ds.typography.inspectorText)
        .foregroundStyle(ds.colors.textPrimary)
        .frame(minWidth: 70)
        .onSubmit {
          let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
          guard !trimmed.isEmpty, !options.contains(trimmed) else { return }
          onAdd(trimmed)
          selection.insert(trimmed)
          draftText = ""
        }
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var options = ["18th Century", "Mid-Century", "1980s", "Contemporary"]
    @State private var selection: Set<String> = ["Contemporary"]

    var body: some View {
      InspectorTagInput(options: options, selection: $selection, placeholder: "+ add era…") {
        newValue in
        options.append(newValue)
      }
      .padding()
      .frame(width: 280)
    }
  }
  return PreviewContainer()
}
