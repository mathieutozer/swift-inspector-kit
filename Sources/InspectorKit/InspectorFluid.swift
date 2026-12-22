import DesignSystem
import SwiftUI

// The fluid look: InspectorKit's controls drawn in three materials, as the StoryForge "fluid"
// image-inspector prototype draws them. Glass floats (buttons, popover cards), wells sink
// (anything you type or drag in: fields, dropdowns, the track of a segmented control), beads
// rise (the chosen segment, a toggle that's on, the picked tile).
//
// It needs macOS 26's Liquid Glass. Before that every control draws exactly as it always has:
// each surface below takes the classic fill it replaces and draws only that.

// MARK: - Style

/// Which look InspectorKit draws its controls in.
public enum InspectorStyle: Sendable, Hashable {
  /// Fluid where the system has Liquid Glass (macOS 26 and later), classic before that.
  case automatic
  /// The flat filled pills InspectorKit has always drawn.
  case classic
  /// Glass, wells and beads. Falls back to classic before macOS 26.
  case fluid

  /// Whether this system can draw the fluid look.
  public static var isFluidAvailable: Bool {
    #if os(macOS)
      if #available(macOS 26, *) { return true }
    #endif
    return false
  }

  /// Whether controls draw fluid on this system.
  public var isFluid: Bool {
    self != .classic && Self.isFluidAvailable
  }

  /// How far a chosen control's glow (a toggle chip or segment that's on) reaches past its
  /// edge, in points. A host that clips its rows (a sidebar `List`) leaves this much room
  /// around such a control so the glow isn't cut off.
  public static var chosenGlowReach: CGFloat {
    InspectorFluid.chosenGlowRadius * InspectorFluid.glow + InspectorFluid.chosenGlowDrop
  }
}

extension EnvironmentValues {
  /// Which look InspectorKit draws its controls in. `.automatic` unless a host chooses.
  @Entry public var inspectorStyle: InspectorStyle = .automatic
}

extension EnvironmentValues {
  /// The height of the fluid look's buttons (`InspectorButton`, `GenerateButton`); `nil` for
  /// each button's own. Classic buttons keep their own height.
  @Entry public var inspectorButtonHeight: CGFloat? = nil
}

extension View {
  /// Draws the InspectorKit controls in this view in `style` (to compare the looks side by
  /// side, or to keep a host classic). Fluid still needs macOS 26.
  public func inspectorStyle(_ style: InspectorStyle) -> some View {
    environment(\.inspectorStyle, style)
  }

  /// Makes the fluid look's buttons in this view `height` tall, so a row of them lines up
  /// with something taller (an engine circle): an icon-only button becomes a circle that
  /// wide, a labelled one a capsule that tall. Classic buttons keep their own height.
  public func inspectorButtonHeight(_ height: CGFloat?) -> some View {
    environment(\.inspectorButtonHeight, height)
  }
}

// MARK: - Measurements

/// The fluid look's numbers, in one place.
enum InspectorFluid {
  /// How deep wells sink and how high beads rise (0 is flat, 1 the default).
  static let depth: Double = 1
  /// How much chosen things glow (0 is none).
  static let glow: Double = 1
  /// A chosen bead's glow: a soft accent halo, kept small enough to stay inside a compact row
  /// (FB-1544: 0.45 / 7pt / 2pt bled past a sidebar row and got clipped).
  static let chosenGlowOpacity: Double = 0.25
  static let chosenGlowRadius: CGFloat = 3
  static let chosenGlowDrop: CGFloat = 1
  /// A capsule: wide enough a radius that any control's corners meet.
  static let round: CGFloat = 1000
  /// A multi-line text well's corners.
  static let editorRadius: CGFloat = 12
  /// A small tile's corners (an icon option, an aspect tile).
  static let tileRadius: CGFloat = 10
  /// A popover card's corners.
  static let cardRadius: CGFloat = 22
  /// An icon-only button's diameter.
  static let iconButtonSize: CGFloat = 22
  /// A `GenerateButton`'s height.
  static let generateHeight: CGFloat = 24

  static let spring = Animation.spring(duration: 0.45, bounce: 0.28)
  static let quick = Animation.spring(duration: 0.26, bounce: 0.2)
}

/// A control's corners by what it is, so each look can round it its own way.
public enum InspectorCorner: Sendable, Hashable {
  /// A one-line field or pill: the field radius classic, a capsule fluid.
  case field
  /// A capsule in both looks.
  case round
  /// A multi-line text well: the field radius classic, rounder fluid.
  case editor
  /// A small tile: `radius` classic, a little rounder fluid.
  case tile(CGFloat)
  /// A floating card: the popover radius classic, rounder fluid.
  case card
  /// The same radius in both looks.
  case fixed(CGFloat)

  /// The corner radius in `ds`, for the fluid look or the classic one.
  public func radius(_ ds: DesignSystem, fluid: Bool) -> CGFloat {
    switch self {
    case .field: fluid ? InspectorFluid.round : ds.radius.inspectorFieldCornerRadius
    case .round: InspectorFluid.round
    case .editor: fluid ? InspectorFluid.editorRadius : ds.radius.inspectorFieldCornerRadius
    case .tile(let radius): fluid ? max(radius, InspectorFluid.tileRadius) : radius
    case .card: fluid ? InspectorFluid.cardRadius : ds.radius.inspectorPopoverCornerRadius
    case .fixed(let radius): radius
    }
  }

  /// The shape: classic corners are SwiftUI's default (as InspectorKit always drew them),
  /// fluid ones continuous.
  func shape(_ ds: DesignSystem, fluid: Bool) -> RoundedRectangle {
    fluid
      ? RoundedRectangle(cornerRadius: radius(ds, fluid: true), style: .continuous)
      : RoundedRectangle(cornerRadius: radius(ds, fluid: false))
  }
}

// MARK: - Surfaces

extension View {
  /// Sunk into the surface, where you type or drag. Classic: `classic` filled in the
  /// classic shape.
  public func inspectorWell(_ corner: InspectorCorner = .field, classic: Color) -> some View {
    modifier(InspectorWellModifier(corner: corner, classic: classic))
  }

  /// A bead that rises off the surface: lit with the accent when `isOn`. Classic: `classic`
  /// filled in the classic shape.
  public func inspectorBead(
    _ corner: InspectorCorner = .round, isOn: Bool = false, tint: Color? = nil, classic: Color
  ) -> some View {
    modifier(InspectorBeadModifier(corner: corner, isOn: isOn, tint: tint, classic: classic))
  }

  /// The chosen thing in a set: a lit bead when on, a well when off (a toggle chip, an icon
  /// option). Classic: `classic` filled in the classic shape.
  public func inspectorChoice(
    _ corner: InspectorCorner = .round, isOn: Bool, tint: Color? = nil, classic: Color
  ) -> some View {
    modifier(InspectorChoiceModifier(corner: corner, isOn: isOn, tint: tint, classic: classic))
  }

  /// Liquid Glass, for what floats: a button, a card. Classic: `classic` filled in the
  /// classic shape (nothing when `nil`).
  public func inspectorGlass(
    _ corner: InspectorCorner = .round, tint: Color? = nil, interactive: Bool = false,
    classic: Color?
  ) -> some View {
    modifier(
      InspectorGlassModifier(corner: corner, tint: tint, interactive: interactive, classic: classic))
  }

  /// The ring that says "this has the keyboard" (or "this needs a look", in `color`): the
  /// classic 1.5pt accent stroke, or a glowing ring that follows the fluid shape.
  public func inspectorFocusRing(
    _ isOn: Bool, _ corner: InspectorCorner = .field, color: Color? = nil
  ) -> some View {
    modifier(InspectorFocusRingModifier(isOn: isOn, corner: corner, color: color))
  }

  /// `.plain`, or (in the fluid look) a press that sinks in and springs back.
  func inspectorPlainButtonStyle() -> some View { modifier(InspectorPlainButtonModifier()) }
}

private struct InspectorWellModifier: ViewModifier {
  let corner: InspectorCorner
  let classic: Color
  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style
  @Environment(\.colorScheme) private var scheme

  func body(content: Content) -> some View {
    let fluid = style.isFluid
    let shape = corner.shape(ds, fluid: fluid)
    if fluid {
      content.background { InspectorWellShape(shape: shape, dark: scheme == .dark) }
    } else {
      content.background(shape.fill(classic))
    }
  }
}

/// A well's fill: a dark wash lit from below-right, shaded from above-left.
private struct InspectorWellShape<S: Shape>: View {
  let shape: S
  let dark: Bool

  var body: some View {
    let depth = InspectorFluid.depth
    shape.fill(
      Color.black.opacity(dark ? 0.28 : 0.055)
        .shadow(
          .inner(
            color: .black.opacity((dark ? 0.6 : 0.16) * min(1, depth)), radius: 3 * depth,
            x: 1.5 * depth, y: 2 * depth)
        )
        .shadow(
          .inner(
            color: .white.opacity((dark ? 0.07 : 0.75) * min(1, depth)), radius: 2 * depth,
            x: -depth, y: -1.5 * depth))
    )
  }
}

private struct InspectorBeadModifier: ViewModifier {
  let corner: InspectorCorner
  let isOn: Bool
  let tint: Color?
  let classic: Color
  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style

  func body(content: Content) -> some View {
    let fluid = style.isFluid
    let shape = corner.shape(ds, fluid: fluid)
    if fluid {
      content.modifier(InspectorRaised(shape: shape, isOn: isOn, tint: tint ?? ds.colors.accent))
    } else {
      content.background(shape.fill(classic))
    }
  }
}

private struct InspectorChoiceModifier: ViewModifier {
  let corner: InspectorCorner
  let isOn: Bool
  let tint: Color?
  let classic: Color
  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style
  @Environment(\.colorScheme) private var scheme

  func body(content: Content) -> some View {
    let fluid = style.isFluid
    let shape = corner.shape(ds, fluid: fluid)
    if !fluid {
      content.background(shape.fill(classic))
    } else if isOn {
      content.modifier(InspectorRaised(shape: shape, isOn: true, tint: tint ?? ds.colors.accent))
    } else {
      content.background { InspectorWellShape(shape: shape, dark: scheme == .dark) }
    }
  }
}

/// A raised bead: a pale (or, when on, accent) fill with a soft drop below-right, a lift of
/// light above-left and a bright rim along its top edge. On, it glows.
private struct InspectorRaised<S: InsettableShape>: ViewModifier {
  let shape: S
  let isOn: Bool
  let tint: Color
  @Environment(\.colorScheme) private var scheme

  func body(content: Content) -> some View {
    let dark = scheme == .dark
    let depth = InspectorFluid.depth
    let glow = InspectorFluid.glow
    content
      .background {
        shape
          .fill(isOn ? AnyShapeStyle(tint.gradient) : AnyShapeStyle(Color.white.opacity(dark ? 0.1 : 0.72)))
          .shadow(
            color: .black.opacity((dark ? 0.5 : 0.16) * min(1, depth)), radius: 4 * depth,
            x: 2 * depth, y: 3 * depth
          )
          .shadow(
            color: .white.opacity((dark ? 0.06 : 0.85) * min(1, depth)), radius: 3 * depth,
            x: -1.5 * depth, y: -2 * depth)
      }
      .overlay {
        shape.strokeBorder(
          LinearGradient(
            colors: [.white.opacity(dark ? 0.22 : 0.9), .white.opacity(0)],
            startPoint: .topLeading, endPoint: .bottomTrailing),
          lineWidth: 0.75
        )
        .allowsHitTesting(false)
      }
      .shadow(
        color: isOn ? tint.opacity(InspectorFluid.chosenGlowOpacity * min(1, glow)) : .clear,
        radius: InspectorFluid.chosenGlowRadius * glow, y: InspectorFluid.chosenGlowDrop)
  }
}

private struct InspectorGlassModifier: ViewModifier {
  let corner: InspectorCorner
  let tint: Color?
  let interactive: Bool
  let classic: Color?
  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style

  func body(content: Content) -> some View {
    let fluid = style.isFluid
    let shape = corner.shape(ds, fluid: fluid)
    #if os(visionOS)
    if let classic {
      content.background(shape.fill(classic))
    } else {
      content
    }
    #else
    if fluid, #available(macOS 26, iOS 26, *) {
      content.glassEffect(.regular.tint(tint).interactive(interactive), in: shape)
    } else if let classic {
      content.background(shape.fill(classic))
    } else {
      content
    }
    #endif
  }
}

private struct InspectorFocusRingModifier: ViewModifier {
  let isOn: Bool
  let corner: InspectorCorner
  let color: Color?
  @Environment(\.design) private var ds
  @Environment(\.inspectorStyle) private var style

  func body(content: Content) -> some View {
    let fluid = style.isFluid
    let tone = color ?? ds.colors.accent
    if fluid {
      content.overlay {
        corner.shape(ds, fluid: true)
          .strokeBorder(tone, lineWidth: 1.5)
          .shadow(color: tone.opacity(0.55 * InspectorFluid.glow), radius: 4 * InspectorFluid.glow)
          .opacity(isOn ? 1 : 0)
          .animation(InspectorFluid.quick, value: isOn)
          .allowsHitTesting(false)
      }
    } else {
      content.overlay(
        corner.shape(ds, fluid: false)
          .strokeBorder(isOn ? tone : Color.clear, lineWidth: isOn ? 1.5 : 0.0)
      )
    }
  }
}

private struct InspectorPlainButtonModifier: ViewModifier {
  @Environment(\.inspectorStyle) private var style

  func body(content: Content) -> some View {
    if style.isFluid { content.buttonStyle(InspectorFluidPress()) } else { content.buttonStyle(.plain) }
  }
}

/// Sinks in a little while pressed and springs back.
struct InspectorFluidPress: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed ? 0.94 : 1)
      .animation(InspectorFluid.quick, value: configuration.isPressed)
  }
}

/// Lets glass shapes inside it merge and morph into each other, on macOS 26. Before that it
/// draws its content as it is.
public struct InspectorGlassGroup<Content: View>: View {
  let spacing: CGFloat
  let content: Content
  @Environment(\.inspectorStyle) private var style

  /// Groups `content`'s glass; shapes closer than `spacing` blend.
  public init(spacing: CGFloat = 8, @ViewBuilder content: () -> Content) {
    self.spacing = spacing
    self.content = content()
  }

  public var body: some View {
    #if os(visionOS)
    content
    #else
    if style.isFluid, #available(macOS 26, iOS 26, *) {
      GlassEffectContainer(spacing: spacing) { content }
    } else {
      content
    }
    #endif
  }
}

// MARK: - Segments

/// A row of segments in a well, a bead sliding under the chosen one: the fluid look of every
/// segmented control in the kit.
struct InspectorFluidSegments<Option: Hashable, Label: View>: View {
  let selection: Option
  let options: [Option]
  /// A segment's width; `nil` shares the row out equally.
  var segmentWidth: CGFloat?
  var height: CGFloat?
  let onSelect: (Option) -> Void
  @ViewBuilder let label: (Option, Bool) -> Label
  @Namespace private var bead
  @Environment(\.design) private var ds

  var body: some View {
    HStack(spacing: 0) {
      ForEach(options, id: \.self) { option in
        let isSelected = option == selection
        Button {
          withAnimation(InspectorFluid.spring) { onSelect(option) }
        } label: {
          label(option, isSelected)
            .foregroundStyle(isSelected ? ds.colors.textPrimary : ds.colors.textSecondary)
            .frame(width: segmentWidth, height: height)
            .frame(
              maxWidth: segmentWidth == nil ? .infinity : nil,
              maxHeight: height == nil ? .infinity : nil)
            .contentShape(Capsule())
            .background {
              if isSelected {
                Color.clear
                  .inspectorBead(.round, classic: .clear)
                  .matchedGeometryEffect(id: "bead", in: bead)
              }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
      }
    }
    .padding(2)
    .inspectorWell(.round, classic: .clear)
  }
}
