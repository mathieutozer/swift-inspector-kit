import InspectorKit
import SwiftUI

struct TextInputView: View {
  @State private var title = "Untitled"
  @State private var notes = "Type here — edits commit automatically after 500ms, or when focus is lost."
  @State private var lastCommitted = ""

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      InspectorSection("Text Field Row") {
        TextFieldRow(label: "Title", value: $title)
      }

      InspectorSection("Debounced Text Editor") {
        SubsectionHeader("Notes")
        DebouncedTextEditor(storeValue: notes) { newValue in
          notes = newValue
          lastCommitted = newValue
        }
        .frame(height: 100)
        .border(Color.secondary.opacity(0.2))

        InspectorRow(
          label: "Committed",
          value: lastCommitted.isEmpty ? "(none yet)" : lastCommitted
        )

        Button("Force Commit") {
          NotificationCenter.default.post(name: .commitTextEdits, object: nil)
        }
      }
    }
  }
}

#Preview {
  ScrollView {
    TextInputView()
      .padding(20)
  }
  .frame(width: 320, height: 400)
}

