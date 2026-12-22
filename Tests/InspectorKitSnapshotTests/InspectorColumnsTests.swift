import Foundation
import Testing

@testable import InspectorKit

struct InspectorColumnsTests {
  @Test(arguments: [CGFloat(330), 408, 492])
  func fieldsShareBothEdges(content: CGFloat) {
    let columns = InspectorColumns.Tracks(width: content)
    let gap = InspectorColumns.gap
    #expect(columns.label >= 94 && columns.label <= 128)
    #expect(columns.value >= InspectorColumns.minimumValueWidth)
    #expect(columns.pair >= 100)
    #expect(columns.pair * 2 + gap == columns.value)
    #expect(columns.label + gap + columns.value == content)
  }

  @Test(arguments: [CGFloat(330), 408, 492])
  func sharedEdgesAcrossRows(width: CGFloat) {
    func measure(_ index: Int, _ width: CGFloat) -> CGSize {
      CGSize(width: width, height: index == 0 ? 18 : 26)
    }
    let pair = InspectorColumns.frames(width: width, count: 3, measure: measure)
    let single = InspectorColumns.frames(width: width, count: 2, measure: measure)
    #expect(pair[0] == single[0])
    #expect(pair[1].minX == single[1].minX)
    #expect(pair[1].maxX + 8 == pair[2].minX)
    #expect(pair[2].maxX == single[1].maxX)
    #expect(single[1].maxX == width)
    #expect(single[0].midY == single[1].midY)
  }

  @Test func largeControlsAndNarrowPairsWrapBelowTheLabel() {
    let well = InspectorColumns.frames(width: 330, count: 2) { i, width in
      CGSize(width: i == 0 ? width : max(255, width), height: i == 0 ? 18 : 28)
    }
    #expect(well[1].minY > well[0].maxY)
    #expect(well[1].minX == 0 && well[1].width == 330)
    let pair = InspectorColumns.frames(width: 250, count: 3) { _, width in
      CGSize(width: width, height: 26)
    }
    #expect(pair[1].minX == 0 && pair[2].maxX == 250)
    #expect(pair[1].minY > pair[0].maxY)
    #expect(pair[1].width == pair[2].width)
  }

  @Test(arguments: [2, 3, 4])
  func intrinsicWidthsAndExtraControlsStack(count: Int) {
    let cells = InspectorColumns.frames(width: 300, count: count) { i, width in
      CGSize(width: i == 0 ? 180 : max(165, width), height: i == 0 ? 36 : 26)
    }
    #expect(cells.count == count)
    #expect(cells.allSatisfy { $0.width == 300 && $0.minX == 0 })
    for (a, b) in zip(cells, cells.dropFirst()) {
      #expect(a.maxY < b.minY)
    }
  }

  @Test func wrappedLabelSetsHeightAndPreservesFieldAlignment() {
    let cells = InspectorColumns.frames(width: 408, count: 2) { i, width in
      CGSize(width: width, height: i == 0 ? 54 : 26)
    }
    #expect(cells[1].minX == InspectorColumns.Tracks(width: 408).label + 8)
    #expect(cells[1].midY == 27)
  }
}
