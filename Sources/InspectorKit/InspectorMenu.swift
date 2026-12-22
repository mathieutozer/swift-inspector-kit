#if os(macOS)

  import AppKit
  import SwiftUI

  /// Presents a native `NSMenu` anchored flush beneath a SwiftUI control.
  ///
  /// Shared by the inspector controls that need a reliably-opening, natively-styled
  /// menu (``InspectorDropdown``, ``InspectorPlusMenu``). SwiftUI's own `Menu` ties
  /// its hit region to the label's intrinsic content, so a stretched or tiny custom
  /// label frequently fails to open — and `.borderlessButton` also clips the custom
  /// label's styling. Driving `NSMenu` directly avoids both problems and restores
  /// real macOS menu behavior: flush positioning, keyboard navigation,
  /// type-to-select, and correct layering.
  final class InspectorMenuController: NSObject {
    weak var anchorView: NSView?
    private var onSelect: ((String) -> Void)?

    /// Pops a native menu beneath the anchor.
    ///
    /// - Parameters:
    ///   - options: The menu item titles.
    ///   - selected: The current value to checkmark, for picker-style menus. Pass
    ///     `nil` for action menus (e.g. an "add" `+`) where nothing is "current".
    ///   - onSelect: Called with the chosen title.
    @MainActor
    func present(
      options: [String],
      selected: String?,
      onSelect: @escaping (String) -> Void
    ) {
      guard let anchorView = anchorView else { return }
      self.onSelect = onSelect

      let menu = NSMenu()
      menu.autoenablesItems = false
      // Line the menu up with the control's width, like a native pull-down. For a
      // tiny control (e.g. the 18pt plus) this is a no-op — the items are wider.
      menu.minimumWidth = anchorView.bounds.width
      for option in options {
        let item = NSMenuItem(
          title: option, action: #selector(menuItemSelected(_:)), keyEquivalent: "")
        item.target = self
        item.representedObject = option
        item.state = (option == selected) ? .on : .off
        item.isEnabled = true
        menu.addItem(item)
      }

      // The anchor is flipped (top-left origin), so `bounds.height` is its bottom
      // edge — placing the menu there drops it just under the control.
      let point = NSPoint(x: 0, y: anchorView.bounds.height + 2)
      menu.popUp(positioning: nil, at: point, in: anchorView)
    }

    @MainActor
    @objc private func menuItemSelected(_ sender: NSMenuItem) {
      guard let value = sender.representedObject as? String else { return }
      onSelect?(value)
    }
  }

  /// A zero-cost AppKit view that gives ``InspectorMenuController`` an anchor with
  /// the control's geometry while staying transparent to hit-testing, so clicks
  /// always reach the SwiftUI button in front of it.
  struct InspectorMenuAnchor: NSViewRepresentable {
    let controller: InspectorMenuController

    func makeNSView(context: Context) -> NSView {
      let view = PassthroughView()
      controller.anchorView = view
      return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
      controller.anchorView = nsView
    }

    /// Flipped so anchoring math uses a top-left origin, and transparent to
    /// hit-testing so it never intercepts the button's clicks.
    final class PassthroughView: NSView {
      override var isFlipped: Bool { true }
      override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
  }

#endif

#if canImport(UIKit)

  import SwiftUI
  import UIKit

  /// iOS counterpart of the AppKit menu controller.
  ///
  /// The macOS version pops an `NSMenu` imperatively from a button action. UIKit has
  /// no equivalent "pop this menu now" call, so the anchor hosts a hidden `UIButton`
  /// whose `menu` is rebuilt on each `present(options:selected:onSelect:)` and then
  /// fired with `performPrimaryAction()`. The menu therefore appears attached to the
  /// control's frame, the same way it does on macOS.
  final class InspectorMenuController: NSObject {
    weak var anchorView: MenuAnchorView?

    /// Builds and immediately presents the menu beneath the anchor.
    ///
    /// - Parameters:
    ///   - options: The menu item titles.
    ///   - selected: The current value to checkmark, for picker-style menus. Pass
    ///     `nil` for action menus (e.g. an "add" `+`) where nothing is "current".
    ///   - onSelect: Called with the chosen title.
    @MainActor
    func present(
      options: [String],
      selected: String?,
      onSelect: @escaping (String) -> Void
    ) {
      guard let anchorView else { return }
      anchorView.button.menu = UIMenu(
        children: options.map { option in
          UIAction(
            title: option,
            state: option == selected ? .on : .off
          ) { _ in onSelect(option) }
        })
      // `performPrimaryAction()` is the only public way to open a `UIButton`'s menu
      // programmatically. Below 17.4 the control simply doesn't drop its menu — the
      // caller's button press is a no-op rather than a crash.
      if #available(iOS 17.4, *) {
        anchorView.button.performPrimaryAction()
      }
    }
  }

  /// A transparent UIKit view that gives ``InspectorMenuController`` an anchor with
  /// the control's geometry while staying transparent to hit-testing, so taps always
  /// reach the SwiftUI button in front of it.
  struct InspectorMenuAnchor: UIViewRepresentable {
    let controller: InspectorMenuController

    func makeUIView(context: Context) -> MenuAnchorView {
      let view = MenuAnchorView()
      controller.anchorView = view
      return view
    }

    func updateUIView(_ uiView: MenuAnchorView, context: Context) {
      controller.anchorView = uiView
    }
  }

  /// Hosts the hidden menu-presenting button, and passes every touch through.
  final class MenuAnchorView: UIView {
    let button: UIButton = {
      let button = UIButton(type: .custom)
      button.showsMenuAsPrimaryAction = true
      button.alpha = 0
      return button
    }()

    override init(frame: CGRect) {
      super.init(frame: frame)
      backgroundColor = .clear
      addSubview(button)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
      super.layoutSubviews()
      button.frame = bounds
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
  }

#endif
