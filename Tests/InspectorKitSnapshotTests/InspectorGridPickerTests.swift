import SwiftUI
import XCTest

@testable import InspectorKit

/// Arrow keys move the highlight through the grid; typing filters by title and keywords.
final class InspectorGridPickerTests: XCTestCase {
  // A 5-column grid of 12 items:
  //  0  1  2  3  4
  //  5  6  7  8  9
  // 10 11
  private func move(_ index: Int?, _ direction: InspectorGridNavigation.Direction) -> Int? {
    InspectorGridNavigation.move(from: index, direction, count: 12, columns: 5)
  }

  func testAnyArrowWithNothingHighlightedLandsOnTheFirstItem() {
    XCTAssertEqual(move(nil, .down), 0)
    XCTAssertEqual(move(nil, .left), 0)
    XCTAssertEqual(move(99, .up), 0)
  }

  func testLeftAndRightRunInReadingOrderAndStopAtTheEnds() {
    XCTAssertEqual(move(4, .right), 5)
    XCTAssertEqual(move(5, .left), 4)
    XCTAssertEqual(move(0, .left), 0)
    XCTAssertEqual(move(11, .right), 11)
  }

  func testUpAndDownMoveByARow() {
    XCTAssertEqual(move(2, .down), 7)
    XCTAssertEqual(move(7, .up), 2)
    XCTAssertEqual(move(2, .up), 2)
  }

  func testDownIntoAShortLastRowLandsOnItsLastItem() {
    XCTAssertEqual(move(6, .down), 11)
    XCTAssertEqual(move(8, .down), 11)
    XCTAssertEqual(move(11, .down), 11)
  }

  func testAnEmptyGridHasNoHighlight() {
    XCTAssertNil(InspectorGridNavigation.move(from: 0, .down, count: 0, columns: 5))
  }

  // Popped up, the search sits below the grid: the same grid, entered from its last row.
  private func moveFlipped(_ index: Int?, _ direction: InspectorGridNavigation.Direction) -> Int? {
    InspectorGridNavigation.move(from: index, direction, count: 12, columns: 5, searchEdge: .bottom)
  }

  func testPoppedUpUpFromTheSearchEntersTheLastRow() {
    XCTAssertEqual(moveFlipped(nil, .up), 10)
  }

  func testPoppedUpDownPastTheLastRowReturnsToTheSearch() {
    XCTAssertNil(moveFlipped(10, .down))
    XCTAssertNil(moveFlipped(11, .down))
    XCTAssertNil(moveFlipped(nil, .down))
  }

  func testPoppedUpTheGridKeepsItsReadingOrder() {
    XCTAssertEqual(moveFlipped(2, .down), 7)
    XCTAssertEqual(moveFlipped(7, .up), 2)
    XCTAssertEqual(moveFlipped(2, .up), 2)
    XCTAssertEqual(moveFlipped(8, .down), 11)
    XCTAssertEqual(moveFlipped(4, .right), 5)
    XCTAssertEqual(moveFlipped(nil, .left), 0)
  }

  func testPoppedDownDownFromTheLastRowStaysPut() {
    XCTAssertEqual(move(11, .down), 11)
    XCTAssertEqual(move(10, .down), 10)
  }

  func testTheEstimatedHeightGrowsWithTheRowsUpToTheGridsMaximum() {
    func picker(_ count: Int, filter: Bool = false, footer: Bool = false)
      -> InspectorGridPicker<Int>
    {
      InspectorGridPicker(
        items: (0..<count).map {
          InspectorPickerItem(id: $0, title: "\($0)", visual: .icon("sun.max"))
        },
        selection: nil, categories: filter ? ["A"] : [], allowsNone: footer, width: 200,
        maxGridHeight: 300, onPick: { _ in })
    }
    // 200pt fits three 60pt icon cells a row, each 54pt tall, with 8pt between rows.
    XCTAssertEqual(picker(3).estimatedHeight(fieldHeight: 22), 22 + 8 + 54 + 4)
    XCTAssertEqual(picker(4).estimatedHeight(fieldHeight: 22), 22 + 8 + 54 * 2 + 8 + 4)
    XCTAssertEqual(picker(300).estimatedHeight(fieldHeight: 22), 22 + 8 + 300)
    XCTAssertEqual(
      picker(3, filter: true, footer: true).estimatedHeight(fieldHeight: 22),
      22 + 8 + 22 + 8 + 54 + 4 + 8 + 24)
  }

  func testClearingTheQueryGoesBackToTheSelection() {
    for edge in [VerticalEdge.top, .bottom] {
      XCTAssertEqual(
        InspectorGridPicker<Int>.rehighlightTarget(
          query: "", selection: 3, visible: [1, 2, 3], searchEdge: edge), 3)
    }
  }

  func testAQueryHighlightsTheFirstMatch() {
    for edge in [VerticalEdge.top, .bottom] {
      XCTAssertEqual(
        InspectorGridPicker<Int>.rehighlightTarget(
          query: "a", selection: 3, visible: [1, 2], searchEdge: edge), 1)
    }
  }

  func testPoppedUpClearingTheQueryWithNothingSelectedHighlightsNothing() {
    // So ↑ from the search below enters the last row, as it does when the card opens.
    XCTAssertNil(
      InspectorGridPicker<Int>.rehighlightTarget(
        query: "", selection: nil, visible: [1, 2, 3], searchEdge: .bottom))
    XCTAssertEqual(
      InspectorGridPicker<Int>.rehighlightTarget(
        query: "", selection: nil, visible: [1, 2, 3], searchEdge: .top), 1)
  }

  func testColumnsFitTheWidth() {
    // The design's 237pt popover content: five 44pt swatches, three image cells.
    XCTAssertEqual(InspectorGridNavigation.columns(fitting: 237, minimumWidth: 42, spacing: 4), 5)
    XCTAssertEqual(InspectorGridNavigation.columns(fitting: 237, minimumWidth: 68, spacing: 6), 3)
    XCTAssertEqual(InspectorGridNavigation.columns(fitting: 296, minimumWidth: 68, spacing: 6), 4)
    XCTAssertEqual(InspectorGridNavigation.columns(fitting: 20, minimumWidth: 68, spacing: 6), 1)
  }

  func testAGivenColumnCountOverridesTheFit() {
    // Three portrait tiles across whatever the width, never fewer than one.
    XCTAssertEqual(
      InspectorGridNavigation.columns(fixed: 3, fitting: 296, minimumWidth: 68, spacing: 6), 3)
    XCTAssertEqual(
      InspectorGridNavigation.columns(fixed: 0, fitting: 296, minimumWidth: 68, spacing: 6), 1)
    XCTAssertEqual(
      InspectorGridNavigation.columns(fixed: nil, fitting: 296, minimumWidth: 68, spacing: 6), 4)
  }

  func testTheEstimatedHeightFollowsAGivenColumnCount() {
    func picker(columns: Int?) -> InspectorGridPicker<Int> {
      InspectorGridPicker(
        items: (0..<4).map {
          InspectorPickerItem(id: $0, title: "\($0)", visual: .icon("sun.max"))
        },
        selection: nil, width: 200, maxGridHeight: 300, columns: columns, onPick: { _ in })
    }
    // Three fit by width (one row of three, one of one); two a row makes two full rows; four
    // a row makes one.
    XCTAssertEqual(picker(columns: nil).estimatedHeight(fieldHeight: 22), 22 + 8 + 54 * 2 + 8 + 4)
    XCTAssertEqual(picker(columns: 2).estimatedHeight(fieldHeight: 22), 22 + 8 + 54 * 2 + 8 + 4)
    XCTAssertEqual(picker(columns: 4).estimatedHeight(fieldHeight: 22), 22 + 8 + 54 + 4)
  }

  func testImageCellsTakeTheGridsAspectRatio() {
    // 4:3 by default; a host passes its images' own, such as 2:3 poses or 1:1 faces.
    XCTAssertEqual(InspectorPickerCell<Int>.imageHeight(width: 72, aspectRatio: 4.0 / 3.0), 54)
    XCTAssertEqual(InspectorPickerCell<Int>.imageHeight(width: 70, aspectRatio: 2.0 / 3.0), 105)
    XCTAssertEqual(InspectorPickerCell<Int>.imageHeight(width: 70, aspectRatio: 1), 70)
  }

  func testSearchMatchesEveryWordInTitleOrKeywords() {
    XCTAssertTrue(InspectorPickerSearch.matches("", title: "Hazel"))
    XCTAssertTrue(InspectorPickerSearch.matches("haz", title: "Hazel"))
    XCTAssertTrue(InspectorPickerSearch.matches("brown", title: "Hazel", keywords: ["brown", "gold"]))
    XCTAssertTrue(InspectorPickerSearch.matches("light blue", title: "Light blue"))
    XCTAssertTrue(InspectorPickerSearch.matches("blue light", title: "Light blue"))
    XCTAssertFalse(InspectorPickerSearch.matches("dark blue", title: "Light blue"))
  }

  func testSearchIgnoresCaseAndDiacritics() {
    XCTAssertTrue(InspectorPickerSearch.matches("CAFE", title: "Café"))
    XCTAssertTrue(InspectorPickerSearch.matches("café", title: "cafe terrace"))
  }

  func testTheFreeTextRowOffersTheTrimmedQueryOnlyWhenNothingMatches() {
    XCTAssertEqual(
      InspectorPickerFreeText.offered(for: "  behind the counter ", matchCount: 0),
      "behind the counter")
    XCTAssertNil(InspectorPickerFreeText.offered(for: "45", matchCount: 2))
    XCTAssertNil(InspectorPickerFreeText.offered(for: "   ", matchCount: 0))
    XCTAssertNil(InspectorPickerFreeText.offered(for: "", matchCount: 0))
  }
}
