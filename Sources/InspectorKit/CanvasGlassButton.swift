import SwiftUI
import DesignSystem

// MARK: - Size & Variant

public enum CanvasGlassButtonSize: Hashable {
  case small      // 36pt
  case medium     // 52pt — matches reference screenshot avatars
  case large      // 64pt
  case custom(CGFloat)

  public var diameter: CGFloat {
    switch self {
    case .small: return 36
    case .medium: return 52
    case .large: return 64
    case .custom(let v): return v
    }
  }

  var iconSize: CGFloat { diameter * 0.38 }
}

public enum CanvasGlassVariant: Hashable {
  case dark     // Over bright imagery
  case light    // Over dark imagery
  case neutral  // Minimal tint, more transparent

  #if !os(visionOS)
  // Real Liquid Glass using SwiftUI's glass APIs (macOS 26 / iOS 26)
  @available(macOS 26, iOS 26, *)
  var liquidGlass: Glass {
    switch self {
    case .dark:
      // Dark tinted glass — shows background through with darkening, like ref + button
      Glass.regular.tint(.black.opacity(0.34)).interactive()
    case .light:
      Glass.regular.tint(.white.opacity(0.28)).interactive()
    case .neutral:
      Glass.clear.interactive()
    }
  }

  @available(macOS 26, iOS 26, *)
  var liquidGlassSubtle: Glass {
    switch self {
    case .dark: Glass.regular.tint(.black.opacity(0.22)).interactive()
    case .light: Glass.regular.tint(.white.opacity(0.18)).interactive()
    case .neutral: Glass.clear
    }
  }

  #endif

  // Fallback colors for <26
  var fallbackTint: Color {
    switch self {
    case .dark: Color.black.opacity(0.38)
    case .light: Color.white.opacity(0.38)
    case .neutral: Color.white.opacity(0.14)
    }
  }

  var foreground: Color {
    switch self {
    case .dark, .neutral: .white
    case .light: Color(white: 0.18)
    }
  }
}

// MARK: - Glass Circle Background (Primitive)

/// Core glass circle primitive using the actual Liquid Glass APIs on macOS 26+,
/// with a material fallback for older OSes. This is the visual foundation for `CanvasGlassButton`.
public struct CanvasGlassCircleBackground: View {
  var size: CanvasGlassButtonSize
  var variant: CanvasGlassVariant
  var isPressed: Bool = false
  var isHovered: Bool = false

  public init(
    size: CanvasGlassButtonSize = .medium,
    variant: CanvasGlassVariant = .dark,
    isPressed: Bool = false,
    isHovered: Bool = false
  ) {
    self.size = size
    self.variant = variant
    self.isPressed = isPressed
    self.isHovered = isHovered
  }

  public var body: some View {
    #if os(visionOS)
    Circle().fill(.clear).frame(width: size.diameter, height: size.diameter)
      .glassBackgroundEffect(in: Circle())
    #else
    if #available(macOS 26, iOS 26, *) {
      liquidGlassBackground
    } else {
      legacyMaterialBackground
    }
    #endif
  }

  #if !os(visionOS)
  // MARK: Liquid Glass (macOS 26+)

  @available(macOS 26, iOS 26, *)
  private var liquidGlassBackground: some View {
    let d = size.diameter
    return Circle()
      .fill(.clear)
      .frame(width: d, height: d)
      // Real liquid glass with tint + interactive refraction
      .glassEffect(
        isPressed ? variant.liquidGlass : variant.liquidGlass,
        in: .circle
      )
      .scaleEffect(isPressed ? 0.92 : (isHovered ? 1.04 : 1.0))
      .brightness(isPressed ? -0.08 : (isHovered ? 0.05 : 0))
      .animation(.spring(response: 0.28, dampingFraction: 0.78), value: isPressed)
      .animation(.spring(response: 0.32, dampingFraction: 0.72), value: isHovered)
      // Lift shadow — liquid glass already has depth, but we keep a soft contact shadow for canvas legibility
//      .shadow(color: .black.opacity(0.24), radius: 12, x: 0, y: 5)
  }

  // MARK: Legacy Fallback (<26)

  #endif
  private var legacyMaterialBackground: some View {
    let d = size.diameter
    return ZStack {
      Circle()
        .fill(.ultraThinMaterial)
        .opacity(variant == .light ? 0.78 : 0.92)
      Circle().fill(legacyTint)
      Circle()
        .fill(
          RadialGradient(
            colors: [Color.white.opacity(variant == .dark ? 0.22 : 0.36), Color.white.opacity(0)],
            center: .init(x: 0.32, y: 0.28),
            startRadius: d * 0.08,
            endRadius: d * 0.68
          )
        )
        .blendMode(.overlay)
        .opacity(isHovered ? 1.15 : 1.0)
      Circle()
        .strokeBorder(Color.white.opacity(legacyRim), lineWidth: 1)
        .padding(0.5)
      Circle()
        .strokeBorder(Color.black.opacity(variant == .dark ? 0.18 : 0.1), lineWidth: 0.5)
    }
    .frame(width: d, height: d)
    .shadow(color: .black.opacity(0.28), radius: 12, x: 0, y: 5)
    .shadow(color: .black.opacity(0.18), radius: 3, x: 0, y: 1.5)
    .brightness(isPressed ? -0.10 : (isHovered ? 0.06 : 0))
    .scaleEffect(isPressed ? 0.93 : (isHovered ? 1.04 : 1.0))
    .animation(.spring(response: 0.28, dampingFraction: 0.78), value: isPressed)
    .animation(.spring(response: 0.32, dampingFraction: 0.72), value: isHovered)
  }

  private var legacyTint: Color {
    switch variant {
    case .dark: Color.black.opacity(isPressed ? 0.48 : (isHovered ? 0.32 : 0.38))
    case .light: Color.white.opacity(isPressed ? 0.52 : (isHovered ? 0.32 : 0.38))
    case .neutral: Color.white.opacity(isPressed ? 0.18 : (isHovered ? 0.10 : 0.14))
    }
  }

  private var legacyRim: Double {
    if isPressed { return variant == .dark ? 0.16 : 0.28 }
    return variant == .dark ? 0.26 : 0.48
  }
}

// MARK: - Glass Button Style

public struct GlassCircleButtonStyle: ButtonStyle {
  var size: CanvasGlassButtonSize
  var variant: CanvasGlassVariant
  @State private var isHovered = false

  public init(size: CanvasGlassButtonSize = .medium, variant: CanvasGlassVariant = .dark) {
    self.size = size
    self.variant = variant
  }

  public func makeBody(configuration: Configuration) -> some View {
    Group {
      #if os(visionOS)
      configuration.label
        .font(.system(size: size.iconSize, weight: .medium))
        .foregroundStyle(variant.foreground)
        .frame(width: size.diameter, height: size.diameter)
        .glassBackgroundEffect(in: Circle())
        .scaleEffect(configuration.isPressed ? 0.92 : 1)
      #else
      if #available(macOS 26, iOS 26, *) {
        ZStack {
          configuration.label
            .font(.system(size: size.iconSize, weight: .medium))
            .foregroundStyle(variant.foreground)
            .frame(width: size.diameter, height: size.diameter)
            // Actual Liquid Glass surface — not a blur, real refraction + tint
            .glassEffect(variant.liquidGlass, in: .circle)
        }
        .frame(width: size.diameter, height: size.diameter)
        .contentShape(Circle())
        .scaleEffect(configuration.isPressed ? 0.92 : (isHovered ? 1.04 : 1.0))
        .animation(.spring(response: 0.28, dampingFraction: 0.76), value: configuration.isPressed)
        .animation(.spring(response: 0.32, dampingFraction: 0.72), value: isHovered)
        .onHover { isHovered = $0 }
      } else {
        ZStack {
          CanvasGlassCircleBackground(
            size: size,
            variant: variant,
            isPressed: configuration.isPressed,
            isHovered: isHovered
          )
          configuration.label
            .foregroundStyle(variant.foreground)
            .font(.system(size: size.iconSize, weight: .semibold))
        }
        .frame(width: size.diameter, height: size.diameter)
        .contentShape(Circle())
        .onHover { isHovered = $0 }
        .opacity(configuration.isPressed ? 0.92 : 1.0)
      }
      #endif
    }
  }
}

// MARK: - CanvasGlassButton (Public API)

/// A glass-backed circular button designed to float over background imagery.
/// Uses real Liquid Glass (`glassEffect`) on macOS 26+, with material fallback on older OSes.
///
/// A translucent, refractive circle that shows the underlying content through it.
///
/// ```swift
/// CanvasGlassButton(variant: .dark, size: .medium) { addItem() }
/// ```
public struct CanvasGlassButton: View {
  public let size: CanvasGlassButtonSize
  public let variant: CanvasGlassVariant
  public let icon: String
  public let action: () -> Void

  public init(
    size: CanvasGlassButtonSize = .medium,
    variant: CanvasGlassVariant = .dark,
    icon: String = "plus",
    action: @escaping () -> Void
  ) {
    self.size = size
    self.variant = variant
    self.icon = icon
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: icon)
        .font(.system(size: size.iconSize, weight: .medium))
    }
    .buttonStyle(GlassCircleButtonStyle(size: size, variant: variant))
    .accessibilityLabel("Add")
    .accessibilityAddTraits(.isButton)
  }
}

// MARK: - Previews

#Preview("Liquid Glass Variants") {
  VStack(spacing: 20) {
    HStack(spacing: 18) {
      CanvasGlassButton(size: .small, variant: .dark) {}
      CanvasGlassButton(size: .medium, variant: .dark) {}
      CanvasGlassButton(size: .large, variant: .dark) {}
    }
    HStack(spacing: 18) {
      CanvasGlassButton(size: .medium, variant: .light, icon: "plus") {}
      CanvasGlassButton(size: .medium, variant: .neutral, icon: "plus") {}
      CanvasGlassButton(size: .medium, variant: .dark, icon: "xmark") {}
    }
    HStack(spacing: 18) {
      CanvasGlassButton(size: .medium, variant: .dark, icon: "sparkles") {}
      CanvasGlassButton(size: .medium, variant: .dark, icon: "wand.and.stars") {}
    }
    .padding(16)
    .background(LinearGradient(colors: [.teal, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
    .clipShape(RoundedRectangle(cornerRadius: 12))
  }
  .padding()
}
