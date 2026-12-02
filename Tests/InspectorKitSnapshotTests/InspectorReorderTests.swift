import XCTest

@testable import InspectorKit

/// Dropping one item on another: forward moves go after the target, backward moves before it,
/// so both ends are reachable.
final class InspectorReorderTests: XCTestCase {
  private let order = ["A", "B", "C", "D"]

  func testMovingForwardLandsAfterTheTarget() {
    XCTAssertEqual(InspectorReorder.move("A", onto: "D", in: order), ["B", "C", "D", "A"])
    XCTAssertEqual(InspectorReorder.move("B", onto: "C", in: order), ["A", "C", "B", "D"])
  }

  func testMovingBackLandsBeforeTheTarget() {
    XCTAssertEqual(InspectorReorder.move("D", onto: "A", in: order), ["D", "A", "B", "C"])
    XCTAssertEqual(InspectorReorder.move("C", onto: "B", in: order), ["A", "C", "B", "D"])
  }

  func testUnknownOrSameItemsChangeNothing() {
    XCTAssertEqual(InspectorReorder.move("A", onto: "A", in: order), order)
    XCTAssertEqual(InspectorReorder.move("X", onto: "A", in: order), order)
  }

  func testPayloadsDontCrossScopes() {
    let payload = InspectorReorder.payload(scope: "tags", id: "A")
    XCTAssertEqual(InspectorReorder.movedID(from: payload, scope: "tags"), "A")
    XCTAssertNil(InspectorReorder.movedID(from: payload, scope: "other"))
  }
}
