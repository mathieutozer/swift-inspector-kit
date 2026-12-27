import SwiftUI
import XCTest

@testable import InspectorKit

#if os(macOS)
  import AppKit
  import DesignSystem
#endif

@MainActor final class ScrubWriteCoalescerTests: XCTestCase {
  /// A clock the test moves by hand.
  private final class ManualClock {
    var now = ContinuousClock.now
    func advance(_ duration: Duration) { now += duration }
  }

  func testFirstChangeWritesAtOnceAndLaterOnesWaitForTheInterval() {
    let clock = ManualClock()
    let coalescer = ScrubWriteCoalescer<Int>(now: { clock.now })
    var writes: [Int] = []
    coalescer.begin(from: 10)
    coalescer.submit(11, interval: .milliseconds(16)) { writes.append($0) }
    XCTAssertEqual(writes, [11])
    clock.advance(.milliseconds(4))
    coalescer.submit(12, interval: .milliseconds(16)) { writes.append($0) }
    coalescer.submit(13, interval: .milliseconds(16)) { writes.append($0) }
    XCTAssertEqual(writes, [11], "changes inside one interval wait")
    XCTAssertTrue(coalescer.hasPending)
    clock.advance(.milliseconds(20))
    coalescer.submit(14, interval: .milliseconds(16)) { writes.append($0) }
    XCTAssertEqual(writes, [11, 14], "the newest value replaces the held ones")
    XCTAssertFalse(coalescer.hasPending)
  }

  func testFinishWritesTheHeldValueAtOnce() {
    let clock = ManualClock()
    let coalescer = ScrubWriteCoalescer<Int>(now: { clock.now })
    var writes: [Int] = []
    coalescer.begin(from: 0)
    coalescer.submit(1, interval: .seconds(10)) { writes.append($0) }
    coalescer.submit(5, interval: .seconds(10)) { writes.append($0) }
    XCTAssertEqual(writes, [1])
    coalescer.finish()
    XCTAssertEqual(writes, [1, 5])
    coalescer.finish()
    XCTAssertEqual(writes, [1, 5], "finishing twice writes nothing more")
  }

  func testRepeatsOfTheLastWrittenValueAreDropped() {
    let coalescer = ScrubWriteCoalescer<Int>()
    var writes: [Int] = []
    coalescer.begin(from: 3)
    coalescer.submit(3, interval: .zero) { writes.append($0) }
    XCTAssertEqual(writes, [], "the start value is what the host already has")
    coalescer.submit(4, interval: .zero) { writes.append($0) }
    coalescer.submit(4, interval: .zero) { writes.append($0) }
    coalescer.submit(4, interval: .zero) { writes.append($0) }
    XCTAssertEqual(writes, [4])
  }

  func testAHeldValueScrubbedBackToTheWrittenOneIsDropped() {
    let clock = ManualClock()
    let coalescer = ScrubWriteCoalescer<Int>(now: { clock.now })
    var writes: [Int] = []
    coalescer.begin(from: 0)
    coalescer.submit(1, interval: .seconds(10)) { writes.append($0) }
    coalescer.submit(2, interval: .seconds(10)) { writes.append($0) }
    coalescer.submit(1, interval: .seconds(10)) { writes.append($0) }
    coalescer.finish()
    XCTAssertEqual(writes, [1])
  }

  func testAHeldValueIsWrittenOnceTheIntervalPasses() async {
    let coalescer = ScrubWriteCoalescer<Int>()
    var writes: [Int] = []
    coalescer.begin(from: 0)
    coalescer.submit(1, interval: .milliseconds(30)) { writes.append($0) }
    coalescer.submit(2, interval: .milliseconds(30)) { writes.append($0) }
    XCTAssertEqual(writes, [1])
    try? await Task.sleep(for: .milliseconds(150))
    XCTAssertEqual(writes, [1, 2], "a drag that never ends still writes its newest value")
  }

  #if os(macOS)
    /// FB-1796: a scrub writes repeats of a value once, and its last value on release. SwiftUI
    /// ends a host's outer drag observer (how a host brackets a scrub as one undo step) before
    /// the field's own drag, so the last value has landed by the host's next main-actor turn.
    func testScrubWritesEachValueOnceAndTheLastBeforeTheDragEnds() throws {
      var value = 30
      var writes: [Int] = []
      var valueWhenHostSawTheEnd: Int?
      var valueOnTheHostsNextTurn: Int?
      let field = DragStepperField(
        label: "W",
        value: Binding(get: { value }, set: { value = $0; writes.append($0) }), range: 0...100
      )
      .simultaneousGesture(
        DragGesture(minimumDistance: 0).onEnded { _ in
          valueWhenHostSawTheEnd = value
          Task { @MainActor in valueOnTheHostsNextTurn = value }
        })
      // Long enough that nothing held is written before the release.
      .inspectorScrubWriteInterval(.seconds(30))
      let host = NSHostingView(rootView: field.frame(width: 215).environment(\.design, .macOS))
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
      defer { window.close() }

      let x = DesignSystem.macOS.spacing.inspectorFieldHorizontalPadding + 4
      func send(_ type: NSEvent.EventType, _ dx: CGFloat = 0) throws {
        let event = try XCTUnwrap(
          NSEvent.mouseEvent(
            with: type, location: CGPoint(x: x + dx, y: window.frame.height / 2),
            modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, eventNumber: 1, clickCount: 1,
            pressure: type == .leftMouseUp ? 0 : 1))
        NSApplication.shared.sendEvent(event)
        RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.02))
      }

      try send(.leftMouseDown)
      try send(.leftMouseDragged, 2)
      XCTAssertEqual(writes, [31], "the first step writes at once")
      try send(.leftMouseDragged, 3)
      XCTAssertEqual(writes, [31], "a move inside the same step writes nothing")
      try send(.leftMouseDragged, 10)
      try send(.leftMouseDragged, 14)
      XCTAssertEqual(writes, [31], "steps inside the interval wait for it")
      try send(.leftMouseUp, 14)
      XCTAssertEqual(writes, [31, 37], "the release writes the newest value, once")
      XCTAssertEqual(
        valueWhenHostSawTheEnd, 31, "the host's drag ends before the field writes its last value")
      XCTAssertEqual(valueOnTheHostsNextTurn, 37)
    }
  #endif
}
