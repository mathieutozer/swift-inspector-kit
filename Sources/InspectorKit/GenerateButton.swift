#if canImport(AppKit)
  import AppKit
#endif
#if canImport(UIKit)
  import UIKit
#endif
import DesignSystem
import SwiftUI

/// Consistent generate/apply button used at the bottom of every pane.
/// Always `.borderedProminent.controlSize(.small)` with full-width label.
public struct GenerateButton: View {
  let label: String
  let icon: String
  var tint: Color?
  var disabled: Bool = false
  let action: () -> Void

  public init(
    label: String,
    icon: String,
    tint: Color? = nil,
    disabled: Bool = false,
    action: @escaping () -> Void
  ) {
    self.label = label
    self.icon = icon
    self.tint = tint
    self.disabled = disabled
    self.action = action
  }

  public var body: some View {
    Button {
      // Resign first responder to force any focused text editor to commit immediately
      // via its onChange(of: isFocused) handler — this is synchronous in AppKit.
      #if os(macOS)
        NSApp.keyWindow?.makeFirstResponder(nil)
      #else
        UIApplication.shared.sendAction(
          #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
      #endif
      // Also post notification as a backup for any other uncommitted editors.
      NotificationCenter.default.post(name: .commitTextEdits, object: nil)
      DispatchQueue.main.async {
        action()
      }
    } label: {
      Label(label, systemImage: icon)
        .frame(maxWidth: .infinity)
    }
    .modifier(GenerateButtonStyle())
    .tint(tint)
    .controlSize(.small)
    .disabled(disabled)
  }
}

/// `.borderedProminent`, or Liquid Glass's prominent button in the fluid look.
private struct GenerateButtonStyle: ViewModifier {
  @Environment(\.inspectorStyle) private var style

  func body(content: Content) -> some View {
    if style.isFluid, #available(macOS 26, iOS 26, *) {
      content.buttonStyle(.glassProminent)
    } else {
      content.buttonStyle(.borderedProminent)
    }
  }
}

#Preview {
  VStack(spacing: 8) {
    GenerateButton(label: "Generate", icon: "sparkles") {}
    GenerateButton(label: "Generate", icon: "sparkles", tint: .purple) {}
    GenerateButton(label: "Generate", icon: "sparkles", disabled: true) {}
  }
  .padding()
  .frame(width: 240)
}
