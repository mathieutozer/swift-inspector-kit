import DesignSystem
import SwiftUI

/// A circular “+” button that opens a native menu of options — the menu
/// counterpart to ``InspectorPlusButton``.
///
/// Always renders the inspector's circular plus label (``InspectorPlusButtonLabel``)
/// and opens reliably via ``InspectorMenuController``. Use this instead of wrapping
/// ``InspectorPlusButtonLabel`` in a SwiftUI `Menu`, which loses both the circular
/// styling and reliable hit-testing on macOS.
public struct InspectorPlusMenu: View {
  private let options: [String]
  private let onSelect: (String) -> Void
  @State private var controller = InspectorMenuController()

  public init(options: [String], onSelect: @escaping (String) -> Void) {
    self.options = options
    self.onSelect = onSelect
  }

  public var body: some View {
    Button {
      // No `selected` — this is an "add" action menu, not a picker, so nothing
      // is checkmarked.
      controller.present(options: options, selected: nil, onSelect: onSelect)
    } label: {
      InspectorPlusButtonLabel()
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .background(InspectorMenuAnchor(controller: controller))
  }
}

#Preview {
  InspectorPlusMenu(options: ["Watercolor Wash", "Ink Details", "Pencil Outline"]) { selected in
    print("Selected: \(selected)")
  }
  .padding()
}
