import DesignSystem
import SwiftUI

/// A dropdown menu for inspector controls that matches the pill/field style.
///
/// The trigger is a fully custom SwiftUI `Button` (so the whole pill is styled
/// and reliably clickable), and the options are presented as a native `NSMenu`
/// popped flush beneath the field via ``InspectorMenuController``. SwiftUI's own
/// `Menu` was unusable here: with a stretched custom label its hit region
/// collapses to the label's intrinsic content, so the menu appeared not to open.
/// Driving `NSMenu` directly restores real macOS menu behavior — flush
/// positioning, keyboard navigation, type-to-select, correct layering — while the
/// pill stays pure SwiftUI. All of this is internal; consumers keep the same
/// `InspectorDropdown` API.
public struct InspectorDropdown: View {
  private let iconName: String?
  private let customIcon: AnyView?
  private let customDropdownIconName: String?
  @Binding var selection: String
  let options: [String]
  private let action: (() -> Void)?
  @Environment(\.design) var ds
  @State private var controller = InspectorMenuController()

  public init(icon: String? = nil, selection: Binding<String>, options: [String], customDropdownIconName: String? = nil) {
    self.customDropdownIconName = customDropdownIconName
    self.iconName = icon
    self.customIcon = nil
    self._selection = selection
    self.options = options
    self.action = nil
  }

  public init<I: View>(selection: Binding<String>, options: [String], @ViewBuilder icon: () -> I) {
    self.iconName = nil
    self.customIcon = AnyView(icon())
    self._selection = selection
    self.options = options
    self.customDropdownIconName = nil
    self.action = nil
  }

  public init(icon: String? = nil, text: String, customDropdownIconName: String? = nil, action: @escaping () -> Void) {
    self.customDropdownIconName = customDropdownIconName
    self.iconName = icon
    self.customIcon = nil
    self._selection = .constant(text)
    self.options = []
    self.action = action
  }

  public init<I: View>(text: String, @ViewBuilder icon: () -> I, action: @escaping () -> Void) {
    self.iconName = nil
    self.customIcon = AnyView(icon())
    self._selection = .constant(text)
    self.options = []
    self.action = action
    self.customDropdownIconName = nil
  }
  
  private var trailingIconName: String {
    if let customDropdownIconName {
      return customDropdownIconName
    }
    return "chevron.up.chevron.down"
  }

  public var body: some View {
    Button {
      if let action = action {
        action()
      } else {
        controller.present(options: options, selected: selection) { newValue in
          selection = newValue
        }
      }
    } label: {
      HStack(spacing: ds.spacing.xs) {
        if let customIcon = customIcon {
          customIcon
        } else if let iconName = iconName {
          Image(systemName: iconName)
            .font(ds.typography.inspectorSmall(10))
            .foregroundStyle(ds.colors.textSecondary)
        }
        Text(selection)
          .font(ds.typography.inspectorText)
          .foregroundStyle(ds.colors.textPrimary)
          .lineLimit(1)
        Spacer(minLength: ds.spacing.xs)
        Image(systemName: trailingIconName)
          .font(.system(size: 8, weight: .medium))
          .foregroundStyle(ds.colors.textTertiary)
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .frame(minHeight: ds.spacing.inspectorFieldContentMinHeight)
      .padding(.horizontal, ds.spacing.inspectorFieldHorizontalPadding)
      .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
      .background(
        RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
          .fill(ds.colors.inspectorFieldBackground)
      )
      // Make the whole pill — including transparent padding and the spacer — the
      // hit target, not just the text/icon glyphs.
      .contentShape(RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius))
    }
    .buttonStyle(.plain)
    // A transparent, hit-test-passthrough AppKit view that gives the NSMenu
    // something to anchor to (matching the pill's frame). It sits behind the
    // button and never intercepts clicks.
    .background(
      Group {
        if action == nil {
          InspectorMenuAnchor(controller: controller)
        }
      }
    )
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var selection = "Normal"

    var body: some View {
      InspectorDropdown(
        icon: "droplet",
        selection: $selection,
        options: ["Normal", "Multiply", "Screen", "Overlay"]
      )
      .padding()
      .frame(width: 200)
    }
  }
  return PreviewContainer()
}
