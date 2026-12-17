import DesignSystem
import SwiftUI

#if canImport(AppKit)
  import AppKit
#endif
#if canImport(UIKit)
  import UIKit
#endif

/// Consistent generate/apply button used at the bottom of every pane.
/// `.borderedProminent.controlSize(.small)` with a full-width label; in the fluid look, a
/// capsule of accent-tinted glass.
public struct GenerateButton: View {
  let label: String
  let icon: String?
  var tint: Color?
  var disabled: Bool = false
  let action: () -> Void

  public init(
    label: String,
    icon: String? = nil,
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

  static func resolvedIcon(_ icon: String?) -> String? {
    guard let icon, !icon.isEmpty else { return nil }
    return icon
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
      Group {
        if let icon = Self.resolvedIcon(icon) {
          Label(label, systemImage: icon)
        } else {
          Text(label)
        }
      }
      .frame(maxWidth: .infinity)
    }
    .modifier(GenerateButtonStyle(tint: tint))
    .tint(tint)
    .controlSize(.small)
    .disabled(disabled)
  }
}

/// `.borderedProminent`, or (in the fluid look) a capsule of glass tinted with the accent, as
/// tall as `inspectorButtonHeight` or `InspectorFluid.generateHeight`.
private struct GenerateButtonStyle: ViewModifier {
  let tint: Color?
  @Environment(\.inspectorStyle) private var style

  func body(content: Content) -> some View {
    if style.isFluid {
      content.buttonStyle(FluidGenerateStyle(tint: tint))
    } else {
      content.buttonStyle(.borderedProminent)
    }
  }
}

/// The fluid `GenerateButton`: tinted glass with a white label; plain glass with a faint
/// label while it can't run. Presses in and springs back.
private struct FluidGenerateStyle: ButtonStyle {
  let tint: Color?
  @Environment(\.design) private var ds
  @Environment(\.isEnabled) private var isEnabled
  @Environment(\.inspectorButtonHeight) private var height

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(ds.typography.inspectorText.weight(.semibold))
      .foregroundStyle(isEnabled ? Color.white : ds.colors.textTertiary)
      .padding(.horizontal, ds.spacing.inspectorFieldHorizontalPadding + 4)
      .frame(height: height ?? InspectorFluid.generateHeight)
      .contentShape(Capsule())
      .inspectorGlass(
        .round, tint: isEnabled ? (tint ?? ds.colors.accent) : nil, interactive: isEnabled,
        classic: nil
      )
      .scaleEffect(configuration.isPressed ? 0.96 : 1)
      .animation(InspectorFluid.quick, value: configuration.isPressed)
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
