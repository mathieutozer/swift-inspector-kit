import DesignSystem
import SwiftUI

/// A TextEditor that holds local state and only syncs back to the store on focus loss,
/// preventing cursor-reset issues caused by re-renders on every keystroke.
///
/// Additionally debounces edits while focused (every 500ms) so the store stays
/// reasonably up-to-date, reducing the chance of stale data when generation is triggered.
///
/// Pass `placeholder` for greyed text shown while the field is empty.
///
/// Optionally validated: pass `validate` to show an inline status message and a warning-colored
/// border whenever the current text fails validation. `validate` returns `nil` for valid text, or
/// an error message string to display. Omit it (the default) for the original unvalidated
/// behavior.
public struct DebouncedTextEditor: View {
  let storeValue: String
  let placeholder: String?
  let validate: ((String) -> String?)?
  let onCommit: (String) -> Void

  @State private var localText: String = ""
  @FocusState private var isFocused: Bool
  @State private var debounceTask: Task<Void, Never>?
  @State private var isFindPresented = false

  @Environment(\.design) var ds

  public init(
    storeValue: String, placeholder: String? = nil, validate: ((String) -> String?)? = nil,
    onCommit: @escaping (String) -> Void
  ) {
    self.storeValue = storeValue
    self.placeholder = placeholder
    self.validate = validate
    self.onCommit = onCommit
  }

  private var validationMessage: String? { validate?(localText) }

  public var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      TextEditor(text: $localText)
        .scrollContentBackground(.hidden)
        .focused($isFocused)
        .findNavigatorIfAvailable(isPresented: $isFindPresented)
        .font(ds.typography.inspectorText)
        .foregroundStyle(ds.colors.textPrimary)
        .padding(4)
        .overlay(alignment: .topLeading) {
          if let placeholder, localText.isEmpty {
            // Lined up with the editor's first line: its padding plus the text view's inset.
            Text(placeholder)
              .font(ds.typography.inspectorText)
              .foregroundStyle(ds.colors.textTertiary)
              .padding(.horizontal, 9)
              .padding(.vertical, 4)
              .allowsHitTesting(false)
          }
        }
        .modifier(EditorSurface(isFocused: isFocused, isInvalid: validationMessage != nil))
        .onAppear { localText = storeValue }
        .onChange(of: storeValue) { _, newValue in
          if !isFocused { localText = newValue }
        }
        .onChange(of: isFocused) { _, focused in
          if !focused {
            debounceTask?.cancel()
            if localText != storeValue {
              onCommit(localText)
            }
          }
        }
        .onChange(of: localText) { _, newValue in
          guard isFocused else { return }
          debounceTask?.cancel()
          debounceTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            if newValue != storeValue {
              onCommit(newValue)
            }
          }
        }
        .onReceive(NotificationCenter.default.publisher(for: .commitTextEdits)) { _ in
          debounceTask?.cancel()
          if localText != storeValue {
            onCommit(localText)
          }
        }

      if let validationMessage {
        Text(validationMessage)
          .font(.system(size: 10, weight: .medium))
          .foregroundStyle(ds.colors.warning)
      }
    }
  }
}

/// The editor's well and its ring: classic is a filled rounded rectangle with a hairline
/// that turns accent (or warning) and thicker; fluid is a sunk well with a glowing ring only
/// while it has the keyboard or needs a look.
private struct EditorSurface: ViewModifier {
  let isFocused: Bool
  let isInvalid: Bool
  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style

  func body(content: Content) -> some View {
    if style.isFluid {
      content
        .inspectorWell(.editor, classic: ds.colors.inspectorFieldBackground)
        .inspectorFocusRing(
          isFocused || isInvalid, .editor, color: isInvalid ? ds.colors.warning : nil)
    } else {
      content
        .background(ds.colors.inspectorFieldBackground)
        .cornerRadius(ds.radius.inspectorFieldCornerRadius)
        .overlay(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .strokeBorder(
              isInvalid
                ? ds.colors.warning : (isFocused ? ds.colors.accent : ds.colors.inspectorFieldBorder),
              lineWidth: isFocused || isInvalid ? 1.5 : 0.5
            )
        )
    }
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var text = "Change me and wait 500ms..."

    var body: some View {
      VStack(alignment: .leading) {
        DebouncedTextEditor(storeValue: text) { text = $0 }
          .frame(height: 100)
          .border(Color.gray.opacity(0.3))
        Text("Committed: \(text)")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      .padding()
      .frame(width: 300)
    }
  }
  return PreviewContainer()
}

#Preview("Validated") {
  struct PreviewContainer: View {
    @State private var text = "no placeholder here yet"

    var body: some View {
      DebouncedTextEditor(
        storeValue: text,
        validate: { $0.contains("{$@}") ? nil : "Add {$@} where the subject should be inserted" }
      ) { text = $0 }
        .frame(height: 100)
        .padding()
        .frame(width: 300)
    }
  }
  return PreviewContainer()
}

extension View {
  @ViewBuilder
  fileprivate func findNavigatorIfAvailable(isPresented: Binding<Bool>) -> some View {
    #if os(macOS)
      if #available(macOS 26.0, *) {
        self.findNavigator(isPresented: isPresented)
      } else {
        self
      }
    #else
      self
    #endif
  }
}
