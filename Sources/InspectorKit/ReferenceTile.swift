import DesignSystem
import SwiftUI

/// One of a `ReferenceTile`'s two small switches (send text / send image).
public struct ReferenceTileSwitch {
  /// How the switch reads.
  public enum State: Equatable {
    /// Filled accent: this part is sent.
    case on
    /// Grey: switched off.
    case off
    /// Outlined and dimmed: this engine can't take it; not clickable.
    case unavailable
    /// Orange: switched on but over the engine's limit, so not sent.
    case overLimit
  }

  public var state: State
  /// Explains the state (e.g. why it's unavailable or over the limit).
  public var help: String
  public var action: () -> Void
  /// A spinner in place of the glyph (e.g. while describing an image).
  public var isBusy: Bool

  public init(state: State, help: String, isBusy: Bool = false, action: @escaping () -> Void) {
    self.state = state
    self.help = help
    self.isBusy = isBusy
    self.action = action
  }
}

/// A 58pt reference thumbnail with its name underneath and, optionally, a text (T) switch and an
/// image switch below. Used by an inspector's References strip.
///
/// ```swift
/// ReferenceTile(title: "Heathcliff", textSwitch: text, imageSwitch: image, action: open) {
///   Image("heathcliff").resizable().scaledToFill()
/// }
/// ```
public struct ReferenceTile<Thumbnail: View>: View {
  /// A small badge on the thumbnail.
  public enum Badge: Equatable {
    /// A pin: placed on the canvas.
    case pin
    /// A text label, e.g. "BASE".
    case label(String)
  }

  let title: String
  let subtitle: String?
  let badge: Badge?
  let isDimmed: Bool
  let isSelected: Bool
  let isFlashing: Bool
  let textSwitch: ReferenceTileSwitch?
  let imageSwitch: ReferenceTileSwitch?
  let help: String
  let action: () -> Void
  let thumbnail: Thumbnail

  @Environment(\.design) var ds

  /// Creates a tile. `isDimmed` greys a reference none of whose parts will be sent;
  /// `isSelected` rings the tile whose details are open; `isFlashing` briefly highlights it
  /// (e.g. when something already present is dropped again).
  public init(
    title: String,
    subtitle: String? = nil,
    badge: Badge? = nil,
    isDimmed: Bool = false,
    isSelected: Bool = false,
    isFlashing: Bool = false,
    textSwitch: ReferenceTileSwitch? = nil,
    imageSwitch: ReferenceTileSwitch? = nil,
    help: String = "",
    action: @escaping () -> Void,
    @ViewBuilder thumbnail: () -> Thumbnail
  ) {
    self.title = title
    self.subtitle = subtitle
    self.badge = badge
    self.isDimmed = isDimmed
    self.isSelected = isSelected
    self.isFlashing = isFlashing
    self.textSwitch = textSwitch
    self.imageSwitch = imageSwitch
    self.help = help
    self.action = action
    self.thumbnail = thumbnail()
  }

  private static var side: CGFloat { 58 }

  public var body: some View {
    VStack(spacing: 3) {
      Button(action: action) {
        thumbnail
          .frame(width: Self.side, height: Self.side)
          .clipShape(RoundedRectangle(cornerRadius: ds.radius.sm))
          .overlay(alignment: .topLeading) { badgeView }
          .overlay(
            RoundedRectangle(cornerRadius: ds.radius.sm)
              .strokeBorder(
                isSelected ? ds.colors.accent : (isFlashing ? ds.colors.accent : ds.colors.border),
                lineWidth: isSelected || isFlashing ? 2 : 0.5)
          )
          .opacity(isDimmed ? 0.45 : 1)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .help(help)
      .animation(.easeOut(duration: 0.25), value: isFlashing)

      Text(title)
        .font(ds.typography.caption2)
        .foregroundStyle(isDimmed ? ds.colors.textTertiary : ds.colors.textPrimary)
        .lineLimit(1)
        .frame(width: Self.side + 6)
      if let subtitle {
        Text(subtitle)
          .font(ds.typography.caption2)
          .foregroundStyle(ds.colors.textTertiary)
          .lineLimit(1)
          .frame(width: Self.side + 6)
      }

      if textSwitch != nil || imageSwitch != nil {
        HStack(spacing: 3) {
          if let textSwitch { switchButton(textSwitch, glyph: .text) }
          if let imageSwitch { switchButton(imageSwitch, glyph: .image) }
        }
      }
    }
  }

  @ViewBuilder private var badgeView: some View {
    switch badge {
    case .pin:
      Image(systemName: "mappin")
        .font(.system(size: 8, weight: .bold))
        .foregroundStyle(.white)
        .frame(width: 15, height: 15)
        .background(Circle().fill(ds.colors.accent))
        .padding(3)
    case .label(let text):
      Text(text)
        .font(.system(size: 7, weight: .heavy))
        .foregroundStyle(.white)
        .padding(.horizontal, 4)
        .padding(.vertical, 1.5)
        .background(RoundedRectangle(cornerRadius: 3).fill(ds.colors.accent))
        .padding(3)
    case nil:
      EmptyView()
    }
  }

  private enum Glyph { case text, image }

  private func switchButton(_ item: ReferenceTileSwitch, glyph: Glyph) -> some View {
    let fill: Color
    let foreground: Color
    switch item.state {
    case .on:
      fill = ds.colors.accent
      foreground = .white
    case .overLimit:
      fill = ds.colors.warning
      foreground = .white
    case .off:
      fill = ds.colors.inspectorFieldBackground
      foreground = ds.colors.textSecondary
    case .unavailable:
      fill = .clear
      foreground = ds.colors.textTertiary
    }
    return Button(action: item.action) {
      Group {
        if item.isBusy {
          ProgressView().controlSize(.mini)
        } else if glyph == .text {
          Text("T").font(.system(size: 10, weight: .semibold, design: .serif))
        } else {
          Image(systemName: "photo").font(.system(size: 9, weight: .semibold))
        }
      }
      .foregroundStyle(foreground)
      .frame(width: 27, height: 16)
      .modifier(SwitchSurface(state: item.state, fill: fill))
      .overlay(
        RoundedRectangle(cornerRadius: 4)
          .strokeBorder(
            item.state == .unavailable ? ds.colors.border : Color.clear, lineWidth: 1)
      )
      .opacity(item.state == .unavailable ? 0.6 : 1)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .disabled(item.state == .unavailable)
    .help(item.help)
    .accessibilityLabel(glyph == .text ? "Send text" : "Send image")
    .accessibilityValue(item.state == .on ? "On" : "Off")
  }
}

/// A send switch's surface: classic is a flat fill; fluid sinks when off and rises lit (accent,
/// or warning over the limit) when on.
private struct SwitchSurface: ViewModifier {
  let state: ReferenceTileSwitch.State
  let fill: Color
  @Environment(\.design) private var ds

  func body(content: Content) -> some View {
    switch state {
    case .on, .overLimit, .off:
      content.inspectorChoice(
        .tile(4), isOn: state != .off,
        tint: state == .overLimit ? ds.colors.warning : nil, classic: fill)
    case .unavailable:
      content.background(RoundedRectangle(cornerRadius: 4).fill(fill))
    }
  }
}

#Preview {
  HStack(alignment: .top, spacing: 10) {
    ReferenceTile(
      title: "v3", badge: .label("BASE"), action: {}
    ) {
      Color.gray
    }
    ReferenceTile(
      title: "Heathcliff", badge: .pin,
      textSwitch: .init(state: .on, help: "Sending the description", action: {}),
      imageSwitch: .init(state: .on, help: "Sending the image", action: {}),
      action: {}
    ) {
      Color.brown
    }
    ReferenceTile(
      title: "Lockwood",
      textSwitch: .init(state: .off, help: "Send the description", action: {}),
      imageSwitch: .init(state: .overLimit, help: "Over the limit", action: {}),
      action: {}
    ) {
      Color.teal
    }
    ReferenceTile(
      title: "The Heights", isDimmed: true,
      textSwitch: .init(state: .off, help: "", action: {}),
      imageSwitch: .init(state: .unavailable, help: "No image yet", action: {}),
      action: {}
    ) {
      Color.secondary.opacity(0.2)
    }
  }
  .padding()
}
