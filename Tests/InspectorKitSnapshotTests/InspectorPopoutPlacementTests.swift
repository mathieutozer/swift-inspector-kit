import SwiftUI
import XCTest

@testable import InspectorKit

/// The pop-out card opens below its field unless there's no room there and more above;
/// it then opens upward, and resizing keeps the edge on the field where it is.
final class InspectorPopoutPlacementTests: XCTestCase {
  // A 1000pt-tall visible frame from y 0 to 1000 (AppKit's bottom-left origin), a
  // 200pt-wide pill 22pt tall, and a 220 × 300 card with the 10pt inset.
  private let screen = CGRect(x: 0, y: 0, width: 1600, height: 1000)
  private let card = CGSize(width: 220, height: 300)

  private func pill(y: CGFloat, x: CGFloat = 400) -> CGRect {
    CGRect(x: x, y: y, width: 200, height: 22)
  }

  private func place(_ anchor: CGRect, card: CGSize? = nil, screen: CGRect? = nil)
    -> InspectorPopoutPlacement
  {
    InspectorPopoutPlacement.place(
      anchorFrame: anchor, cardSize: card ?? self.card, inset: 10,
      visibleFrame: screen ?? self.screen)
  }

  func testWithRoomBelowTheCardPopsDownFromThePillsTopLeft() {
    let placement = place(pill(y: 600))
    XCTAssertEqual(placement.direction, .down)
    XCTAssertEqual(placement.corner, CGPoint(x: 390, y: 632))
    XCTAssertEqual(
      placement.cardFrame(height: 300), CGRect(x: 390, y: 332, width: 220, height: 300))
  }

  func testWithoutRoomBelowAndMoreAboveTheCardPopsUpFromThePillsBottomLeft() {
    let placement = place(pill(y: 100))
    XCTAssertEqual(placement.direction, .up)
    XCTAssertEqual(placement.corner, CGPoint(x: 390, y: 90))
    XCTAssertEqual(
      placement.cardFrame(height: 300), CGRect(x: 390, y: 90, width: 220, height: 300))
  }

  func testAJustFittingCardStillPopsDown() {
    // The card's top sits at 332; 332pt below it is exactly a 332pt card.
    XCTAssertEqual(place(pill(y: 300), card: CGSize(width: 220, height: 332)).direction, .down)
    XCTAssertEqual(place(pill(y: 300), card: CGSize(width: 220, height: 333)).direction, .up)
  }

  func testBesideTheFieldTheCardOpensBelowItAtItsWidthWithAGap() {
    // A tall custom field keeps showing: the card hangs 8pt under it,
    // flush with its leading edge.
    let row = CGRect(x: 400, y: 600, width: 320, height: 65)
    let placement = InspectorPopoutPlacement.place(
      anchorFrame: row, cardSize: CGSize(width: 320, height: 300), inset: 8, coversField: false,
      visibleFrame: screen)
    XCTAssertEqual(placement.direction, .down)
    XCTAssertEqual(placement.corner, CGPoint(x: 400, y: 592))
  }

  func testBesideTheFieldWithoutRoomBelowTheCardOpensAboveIt() {
    let row = CGRect(x: 400, y: 100, width: 320, height: 65)
    let placement = InspectorPopoutPlacement.place(
      anchorFrame: row, cardSize: CGSize(width: 320, height: 300), inset: 8, coversField: false,
      visibleFrame: screen)
    XCTAssertEqual(placement.direction, .up)
    XCTAssertEqual(placement.corner, CGPoint(x: 400, y: 173))
  }

  func testWhenNeitherSideFitsTheCardTakesTheSideWithMoreRoom() {
    let tall = CGSize(width: 220, height: 900)
    XCTAssertEqual(place(pill(y: 600), card: tall).direction, .down)
    XCTAssertEqual(place(pill(y: 300), card: tall).direction, .up)
  }

  func testTheCardStaysInsideTheScreensSideEdges() {
    XCTAssertEqual(place(pill(y: 600, x: 0)).corner.x, 0)
    XCTAssertEqual(place(pill(y: 600, x: 1500)).corner.x, 1380)
  }

  func testTheAnchoredEdgeIsClampedToTheScreen() {
    // A pill overhanging the top edge: popping down, the card's top stops at the edge.
    XCTAssertEqual(place(pill(y: 995)).corner.y, 1000)
    // A pill overhanging the bottom edge: popping up, the card's bottom stops at it.
    let low = place(pill(y: -20))
    XCTAssertEqual(low.direction, .up)
    XCTAssertEqual(low.corner.y, 0)
  }

  func testWithNoScreenTheCardPopsDown() {
    let placement = InspectorPopoutPlacement.place(
      anchorFrame: pill(y: 0), cardSize: card, inset: 10, visibleFrame: nil)
    XCTAssertEqual(placement.direction, .down)
    XCTAssertEqual(placement.corner, CGPoint(x: 390, y: 32))
  }

  func testResizingKeepsTheAnchoredEdgeFixed() {
    let margin = EdgeInsets(top: 16, leading: 24, bottom: 32, trailing: 24)
    let down = place(pill(y: 600))
    let short = down.panelFrame(size: CGSize(width: 268, height: 248), margin: margin)
    let tall = down.panelFrame(size: CGSize(width: 268, height: 348), margin: margin)
    // Popping down, the card's top (panel top minus the top margin) stays at 632.
    XCTAssertEqual(short.maxY - margin.top, 632)
    XCTAssertEqual(tall.maxY - margin.top, 632)
    XCTAssertEqual(short.minX, 366)

    let up = place(pill(y: 100))
    let upShort = up.panelFrame(size: CGSize(width: 268, height: 248), margin: margin)
    let upTall = up.panelFrame(size: CGSize(width: 268, height: 348), margin: margin)
    // Popping up, the card's bottom (panel bottom plus the bottom margin) stays at 90.
    XCTAssertEqual(upShort.minY + margin.bottom, 90)
    XCTAssertEqual(upTall.minY + margin.bottom, 90)
    XCTAssertEqual(upTall.height, 348)
  }
}
