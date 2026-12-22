#if os(macOS)
  import AppKit
  import DesignSystem
  import SwiftUI
  import XCTest

  @testable import InspectorKit

  @MainActor final class InspectorControlInteractionTests: XCTestCase {
    func testClickAndDragAreExclusive() throws {
      var value = 30
      var taps = 0
      let field = InspectorActionStepperField(
        "Shuffle", icon: "dice",
        value: Binding(get: { value }, set: { value = $0 }), range: 0...100
      ) { taps += 1 }
      // A simultaneous drag observer is how a host brackets edits for undo.
      .simultaneousGesture(DragGesture(minimumDistance: 0).onChanged { _ in })
      let window = hostWindow(field)
      defer { window.close() }
      XCTAssertEqual(
        window.frame.height, DesignSystem.macOS.spacing.inspectorControlHeight, accuracy: 0.5)
      let x = DesignSystem.macOS.spacing.inspectorFieldHorizontalPadding + 9
      func send(_ type: NSEvent.EventType, _ dx: CGFloat = 0) throws {
        try dispatch(type, to: window, x: x + dx)
      }
      try send(.leftMouseDown)
      try send(.leftMouseUp)
      XCTAssertEqual(taps, 1)
      XCTAssertEqual(value, 30)
      try send(.leftMouseDown)
      try send(.leftMouseDragged, 2)
      try send(.leftMouseUp, 2)
      XCTAssertEqual(taps, 1)
      XCTAssertEqual(value, 31)
      try send(.leftMouseDown)
      try send(.leftMouseDragged, 18)
      XCTAssertEqual(value, 40)
      try send(.leftMouseDragged, 0)
      try send(.leftMouseUp)
      XCTAssertEqual(taps, 1)
      XCTAssertEqual(value, 31)
      try send(.leftMouseDown, 75)
      try send(.leftMouseUp, 75)
      XCTAssertEqual(taps, 1, "The number itself must remain editable without shuffling")
      try send(.leftMouseDown)
      try send(.leftMouseUp)
      XCTAssertEqual(taps, 2)
      XCTAssertEqual(value, 31)
    }
    func testDisclosureTitleAndTrailingChevronBothToggle() throws {
      var expanded = false
      let header = InspectorDisclosureSection(
        "Path Details", isExpanded: Binding(get: { expanded }, set: { expanded = $0 })
      ) { EmptyView() }
      let window = hostWindow(header)
      defer { window.close() }
      try dispatch(.leftMouseDown, to: window, x: 15)
      try dispatch(.leftMouseUp, to: window, x: 15)
      XCTAssertTrue(expanded)
      try dispatch(.leftMouseDown, to: window, x: window.frame.width - 11)
      try dispatch(.leftMouseUp, to: window, x: window.frame.width - 11)
      XCTAssertFalse(expanded)
    }

    private func hostWindow(_ view: some View) -> NSWindow {
      let host = NSHostingView(rootView: view.frame(width: 215).environment(\.design, .macOS))
      // Dispatch to the isolated hosting window only. No pointer or keyboard input is posted.
      let window = NSWindow(
        contentRect: CGRect(origin: .zero, size: host.fittingSize), styleMask: [.borderless],
        backing: .buffered, defer: false)
      window.isReleasedWhenClosed = false
      window.contentView = host
      window.alphaValue = 0
      window.setFrameOrigin(NSPoint(x: -10000, y: -10000))
      window.orderBack(nil)
      window.displayIfNeeded()
      RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
      host.layoutSubtreeIfNeeded()
      return window
    }

    private func dispatch(_ type: NSEvent.EventType, to window: NSWindow, x: CGFloat) throws {
      let event = try XCTUnwrap(
        NSEvent.mouseEvent(
          with: type, location: CGPoint(x: x, y: window.frame.height / 2), modifierFlags: [],
          timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
          context: nil, eventNumber: 1, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1))
      NSApplication.shared.sendEvent(event)
      RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.02))
    }
  }
#endif
