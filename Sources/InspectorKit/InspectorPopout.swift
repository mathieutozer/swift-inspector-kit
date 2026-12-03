#if os(macOS)

  import AppKit
  import SwiftUI

  /// Floats SwiftUI content in a borderless child panel pinned over a control, for
  /// ``InspectorPickerField``'s pop-out grid.
  ///
  /// `NSPopover` can't do this: it always sits beside its anchor behind an arrow,
  /// while the pop-out lays its search field exactly over the field that opened it.
  /// The panel is a child of the control's window, so it moves with it and isn't
  /// clipped by the inspector's scroll view. It has no window shadow — that brings a
  /// grey rim with it — so SwiftUI draws the card's shadow inside a transparent margin
  /// around the card, and a click in that margin counts as a click outside.
  ///
  /// The card opens below the control when it fits there, keeping its top-left corner
  /// `inset` up and left of the anchor's and growing downward as SwiftUI resizes it. When
  /// it doesn't fit below and there's more room above, it opens upward instead: its
  /// bottom-left corner `inset` down and left of the anchor's, growing upward, with the
  /// content built for that direction (search at the bottom). See
  /// ``InspectorPopoutPlacement``. It fades in to full opacity, and fades back out
  /// when it closes — on Escape, on a pick, or when a click elsewhere takes key status
  /// away.
  @MainActor
  final class InspectorPopoutPresenter: NSObject, NSWindowDelegate {
    weak var anchorView: NSView?
    private var panel: PopoutPanel?
    private var hostingView: NSHostingView<PopoutRoot>?
    /// Where the card opened and which way, fixed while it's presented.
    private var placement = InspectorPopoutPlacement(direction: .down, corner: .zero, width: 0)

    var isPresented: Bool { panel != nil }
    /// The look the card is drawn in (the opening control's), which decides how its shadow
    /// is drawn.
    var style = InspectorStyle.automatic

    /// Length of the fade in and of the fade out.
    private static let fadeDuration: TimeInterval = 0.16

    /// Opens the card over the control.
    ///
    /// - Parameters:
    ///   - content: The card for the direction it opens in.
    ///   - width: The card's width.
    ///   - height: The most the card is expected to need, which decides the direction.
    ///   - inset: How far the card's corner sits out from the control's; beside it, the gap.
    ///   - coversField: Whether the card lies over the control or beside it (see
    ///     ``InspectorPopoutPlacement``).
    func present(
      _ content: (InspectorPopoutDirection) -> AnyView, width: CGFloat, height: CGFloat,
      inset: CGFloat, coversField: Bool = true
    ) {
      guard panel == nil, let anchorView, let parent = anchorView.window else { return }
      let anchorFrame = parent.convertToScreen(anchorView.convert(anchorView.bounds, to: nil))
      placement = InspectorPopoutPlacement.place(
        anchorFrame: anchorFrame, cardSize: CGSize(width: width, height: height), inset: inset,
        coversField: coversField, visibleFrame: parent.screen?.visibleFrame)
      let content = content(placement.direction)
      let corner = placement.corner

      let hostingView = NSHostingView(rootView: PopoutRoot(content: content, isFluid: style.isFluid, onResize: nil))
      hostingView.sizingOptions = []
      let panel = PopoutPanel(
        contentRect: NSRect(x: corner.x, y: corner.y, width: width, height: 1),
        styleMask: [.borderless],
        backing: .buffered,
        defer: false)
      panel.isOpaque = false
      panel.backgroundColor = .clear
      panel.hasShadow = false
      panel.isReleasedWhenClosed = false
      panel.appearance = parent.effectiveAppearance
      panel.contentView = hostingView
      panel.delegate = self
      panel.onCancel = { [weak self] in self?.dismiss(restoringFocus: true) }
      panel.cardInsets = PopoutRoot.shadowMargin
      self.panel = panel
      self.hostingView = hostingView
      hostingView.rootView = PopoutRoot(content: content, isFluid: style.isFluid) { [weak self] size in
        self?.resize(to: size)
      }
      resize(to: hostingView.fittingSize)

      panel.alphaValue = 0
      parent.addChildWindow(panel, ordered: .above)
      panel.makeKeyAndOrderFront(nil)
      NSAnimationContext.runAnimationGroup { context in
        context.duration = Self.fadeDuration
        context.timingFunction = CAMediaTimingFunction(name: .easeOut)
        panel.animator().alphaValue = 1
      }
    }

    /// Swaps in the latest content while presented, so the grid follows the host's
    /// state (a selection made elsewhere, thumbnails that finished loading).
    func update(_ content: (InspectorPopoutDirection) -> AnyView) {
      guard let hostingView else { return }
      let onResize = hostingView.rootView.onResize
      hostingView.rootView = PopoutRoot(
        content: content(placement.direction), isFluid: style.isFluid, onResize: onResize)
    }

    /// Fades the panel out. `restoringFocus` hands key status back to the parent
    /// window — for a pick or Escape, not when another window took it.
    func dismiss(restoringFocus: Bool) {
      guard let panel else { return }
      self.panel = nil
      hostingView = nil
      panel.delegate = nil
      let parent = panel.parent
      if restoringFocus { parent?.makeKey() }
      NSAnimationContext.runAnimationGroup { context in
        context.duration = Self.fadeDuration
        context.timingFunction = CAMediaTimingFunction(name: .easeIn)
        panel.animator().alphaValue = 0
      } completionHandler: {
        MainActor.assumeIsolated {
          parent?.removeChildWindow(panel)
          panel.orderOut(nil)
        }
      }
    }

    func windowDidResignKey(_ notification: Notification) {
      dismiss(restoringFocus: false)
    }

    /// Keeps the card's edge on the control where it is — the top popping down, the
    /// bottom popping up — and lets it grow or shrink away from the control. `size`
    /// includes the shadow margin, which hangs outside the card.
    private func resize(to size: CGSize) {
      guard let panel, size.width > 0, size.height > 0 else { return }
      let frame = placement.panelFrame(size: size, margin: PopoutRoot.shadowMargin)
      guard frame != panel.frame else { return }
      panel.setFrame(frame, display: true)
    }
  }

  /// Hosts the card at its natural height with its drop shadow, and reports the size
  /// with the shadow margin, which drives the panel's frame.
  struct PopoutRoot: View {
    let content: AnyView
    /// A glass card draws its own shadow, and flattening it into a group would stop the
    /// glass seeing what's behind it.
    var isFluid = false
    let onResize: ((CGSize) -> Void)?

    /// Room around the card for the shadow (radius 15, 8pt down) to fade out in.
    static let shadowMargin = EdgeInsets(top: 16, leading: 24, bottom: 32, trailing: 24)

    var body: some View {
      card
        .padding(Self.shadowMargin)
        .onGeometryChange(for: CGSize.self) { $0.size } action: { onResize?($0) }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder private var card: some View {
      if isFluid {
        content.fixedSize(horizontal: false, vertical: true)
      } else {
        content
          .fixedSize(horizontal: false, vertical: true)
          .compositingGroup()
          .shadow(
            color: FillEditorImage.popoverShadow.color,
            radius: FillEditorImage.popoverShadow.radius,
            y: FillEditorImage.popoverShadow.y)
      }
    }
  }

  /// A borderless panel that can take key status (borderless windows can't by
  /// default), so the search field gets the keyboard.
  final class PopoutPanel: NSPanel {
    var onCancel: (() -> Void)?
    /// The shadow margin between the panel's edge and the card.
    var cardInsets = EdgeInsets()

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    /// A click in the shadow margin is a click outside the card: close.
    override func sendEvent(_ event: NSEvent) {
      if [.leftMouseDown, .rightMouseDown, .otherMouseDown].contains(event.type) {
        let size = frame.size
        let card = NSRect(
          x: cardInsets.leading,
          y: cardInsets.bottom,
          width: size.width - cardInsets.leading - cardInsets.trailing,
          height: size.height - cardInsets.top - cardInsets.bottom)
        if !card.contains(event.locationInWindow) {
          onCancel?()
          return
        }
      }
      super.sendEvent(event)
    }

    /// Escape when focus has left the search field (e.g. after clicking a filter).
    override func cancelOperation(_ sender: Any?) {
      onCancel?()
    }
  }

  /// Gives ``InspectorPopoutPresenter`` the control's geometry and, while the popout is
  /// open, the latest content. Transparent to hit-testing, so clicks reach the control.
  struct InspectorPopoutAnchor: NSViewRepresentable {
    let presenter: InspectorPopoutPresenter
    /// The card for the direction it opened in.
    let content: (InspectorPopoutDirection) -> AnyView

    func makeNSView(context: Context) -> NSView {
      let view = InspectorMenuAnchor.PassthroughView()
      presenter.anchorView = view
      return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
      presenter.anchorView = nsView
      if presenter.isPresented {
        presenter.update(content)
      }
    }

    func makeCoordinator() -> InspectorPopoutPresenter { presenter }

    /// The field went away while its popout was open: take the popout with it.
    static func dismantleNSView(_ nsView: NSView, coordinator: InspectorPopoutPresenter) {
      coordinator.dismiss(restoringFocus: false)
    }
  }

#endif
