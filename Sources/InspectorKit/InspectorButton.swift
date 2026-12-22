import DesignSystem
import SwiftUI

/// A generic, reusable button for the inspector panel that matches standard aesthetics.
/// Supports borders, prominent styles, optional leading icons, custom roles (e.g. destructive), and tints.
public struct InspectorButton: View {
  let label: String
  let icon: String?
  var tint: Color?
  var isProminent: Bool
  var role: ButtonRole?
  let action: () -> Void

  @Environment(\.design) var ds

  public init(
    _ label: String = "",
    icon: String? = nil,
    tint: Color? = nil,
    isProminent: Bool = false,
    role: ButtonRole? = nil,
    action: @escaping () -> Void
  ) {
    self.label = label
    self.icon = icon
    self.tint = tint
    self.isProminent = isProminent
    self.role = role
    self.action = action
  }

  public var body: some View {
    Button(role: role, action: action) {
      HStack(spacing: ds.spacing.xs) {
        if let icon = icon {
          Image(systemName: icon)
            .font(ds.typography.inspectorSmall(9))
        }
        if !label.isEmpty {
          Text(label)
            .font(ds.typography.inspectorText.weight(.semibold))
        }
      }
      .frame(minHeight: InspectorMetrics.isTouch ? 28 : 14)
    }
    .buttonStyle(
      InspectorButtonStyle(
        isProminent: isProminent, tint: tint, role: role, isIconOnly: label.isEmpty))
  }
}

// MARK: - Inspector Button Style

public struct InspectorButtonStyle: ButtonStyle {
  let isProminent: Bool
  let tint: Color?
  let role: ButtonRole?
  let isIconOnly: Bool
  @Environment(\.design) var ds
  @Environment(\.inspectorStyle) private var style
  @Environment(\.inspectorButtonHeight) private var buttonHeight

  /// The button's fill and glyph color. An icon-only destructive button (a row's trash) is a
  /// quiet gray glyph with no fill, as the spec draws it: the red is kept for a destructive
  /// button with a label, and for a prominent one.
  static func palette(
    _ ds: DesignSystem, isProminent: Bool, tint: Color?, isDestructive: Bool, isIconOnly: Bool
  ) -> (background: Color, foreground: Color) {
    switch (isDestructive, isProminent) {
    case (true, true): (.red, .white)
    case (true, false) where isIconOnly: (.clear, ds.colors.textSecondary)
    case (true, false): (Color.red.opacity(0.15), .red)
    case (false, true): (tint ?? ds.colors.accent, .white)
    case (false, false): (ds.colors.inspectorFieldBackground, ds.colors.textPrimary)
    }
  }

  public func makeBody(configuration: Configuration) -> some View {
    let (backgroundFill, foregroundColor) = Self.palette(
      ds, isProminent: isProminent, tint: tint, isDestructive: role == .destructive,
      isIconOnly: isIconOnly)

    let horizontalPadding = isIconOnly ? 0.0 : ds.spacing.inspectorFieldHorizontalPadding
    let verticalPadding = isIconOnly ? 0.0 : ds.spacing.inspectorFieldVerticalPadding

    if style.isFluid {
      fluidBody(configuration, foreground: foregroundColor, isBare: backgroundFill == .clear)
    } else {
      configuration.label
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .frame(width: isIconOnly ? 24 : nil, height: isIconOnly ? 20 : nil)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .fill(backgroundFill)
        )
        .contentShape(Rectangle())
        .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
  }

  /// Glass that floats: clear for a plain button, tinted for a prominent or destructive one
  /// (an icon-only destructive one, a row's trash, is clear glass with its gray glyph, like the
  /// buttons beside it). An icon-only button is a circle, a labelled one a capsule, both
  /// `inspectorButtonHeight` tall when a host sets it. Presses in and springs back.
  private func fluidBody(_ configuration: Configuration, foreground: Color, isBare: Bool)
    -> some View
  {
    let isDestructive = role == .destructive
    let glassTint: Color? =
      switch (isDestructive, isProminent) {
      case (true, true): Color.red
      case (true, false): isBare ? nil : Color.red.opacity(0.18)
      case (false, true): tint ?? ds.colors.accent
      case (false, false): nil
      }
    let diameter = buttonHeight ?? InspectorFluid.iconButtonSize
    return configuration.label
      .foregroundStyle(foreground)
      .padding(.horizontal, isIconOnly ? 0 : ds.spacing.inspectorFieldHorizontalPadding + 2)
      .padding(
        .vertical,
        isIconOnly || buttonHeight != nil ? 0 : ds.spacing.inspectorFieldVerticalPadding)
      .frame(width: isIconOnly ? diameter : nil, height: isIconOnly ? diameter : buttonHeight)
      .contentShape(isIconOnly ? AnyShape(Circle()) : AnyShape(Capsule()))
      .modifier(FluidButtonSurface(isIconOnly: isIconOnly, tint: glassTint))
      .scaleEffect(configuration.isPressed ? 0.94 : 1)
      .animation(InspectorFluid.quick, value: configuration.isPressed)
  }
}

/// A button's glass: a circle for an icon, a capsule for a label.
private struct FluidButtonSurface: ViewModifier {
  let isIconOnly: Bool
  let tint: Color?

  func body(content: Content) -> some View {
    #if os(visionOS)
    content.inspectorGlass(.round, tint: tint, interactive: true, classic: nil)
    #else
    if isIconOnly, #available(macOS 26, iOS 26, *) {
      content.glassEffect(.regular.tint(tint).interactive(), in: Circle())
    } else {
      content.inspectorGlass(.round, tint: tint, interactive: true, classic: nil)
    }
    #endif
  }
}

#Preview {
  VStack(spacing: 8) {
    InspectorButton("Draft with AI", icon: "sparkles") {}
    InspectorButton("Generate", icon: "play.fill", isProminent: true) {}
    InspectorButton("Clear Reference", tint: .red, role: .destructive) {}
  }
  .padding()
  .frame(width: 240)
}
