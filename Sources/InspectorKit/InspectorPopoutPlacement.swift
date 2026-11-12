import CoreGraphics
import SwiftUI

/// Which way an ``InspectorPickerField``'s pop-out card opens from the field.
enum InspectorPopoutDirection: Equatable, Sendable {
  /// Below the field, search on top: the card's top-left sits over the field's.
  case down
  /// Above the field, search at the bottom: the card's bottom-left sits over the field's.
  case up

  /// Where the grid puts its search field: on the edge that covers the field.
  var searchEdge: VerticalEdge { self == .down ? .top : .bottom }
}

/// Where the pop-out card goes on screen, worked out once when it opens.
///
/// The card opens downward when it fits below the field. When it doesn't and there's
/// more room above, it opens upward instead; when it fits neither way it takes the side
/// with more room. Either way it's anchored by the corner that lies over the field —
/// the top-left popping down, the bottom-left popping up — so the search field covers
/// the field, and as the card resizes that edge stays put and the far edge moves.
///
/// Screen coordinates, AppKit's bottom-left origin.
struct InspectorPopoutPlacement: Equatable {
  var direction: InspectorPopoutDirection
  /// The card's anchored corner: top-left popping down, bottom-left popping up.
  var corner: CGPoint
  /// The card's width, without its shadow margin.
  var width: CGFloat

  /// - Parameters:
  ///   - anchorFrame: The field's frame on screen.
  ///   - cardSize: The card's size without its shadow margin; its height is the most
  ///     the card is expected to need.
  ///   - inset: How far the card's corner sits out from the field's, so the search field
  ///     inside it lands over the field. Beside the field, the gap between them.
  ///   - coversField: Whether the card lies over the field (a pill, which the search
  ///     replaces) or beside it, flush with its leading edge (a taller field that stays in
  ///     view: the card opens below it, or above it when there's more room there).
  ///   - visibleFrame: The screen's visible frame, or `nil` when the window has no screen.
  static func place(
    anchorFrame: CGRect, cardSize: CGSize, inset: CGFloat, coversField: Bool = true,
    visibleFrame: CGRect?
  ) -> Self {
    var x = coversField ? anchorFrame.minX - inset : anchorFrame.minX
    let top = coversField ? anchorFrame.maxY + inset : anchorFrame.minY - inset
    let bottom = coversField ? anchorFrame.minY - inset : anchorFrame.maxY + inset
    guard let screen = visibleFrame else {
      return Self(direction: .down, corner: CGPoint(x: x, y: top), width: cardSize.width)
    }
    // Only overhanging a side of the screen moves the card off the field.
    x = min(max(x, screen.minX), screen.maxX - cardSize.width)
    let roomBelow = top - screen.minY
    let roomAbove = screen.maxY - bottom
    if cardSize.height <= roomBelow || roomBelow >= roomAbove {
      return Self(
        direction: .down, corner: CGPoint(x: x, y: min(top, screen.maxY)), width: cardSize.width)
    }
    return Self(
      direction: .up, corner: CGPoint(x: x, y: max(bottom, screen.minY)), width: cardSize.width)
  }

  /// The card's frame at `height`, its anchored edge on ``corner``.
  func cardFrame(height: CGFloat) -> CGRect {
    switch direction {
    case .down: return CGRect(x: corner.x, y: corner.y - height, width: width, height: height)
    case .up: return CGRect(x: corner.x, y: corner.y, width: width, height: height)
    }
  }

  /// The frame of the panel holding the card, `size` including the shadow `margin` that
  /// hangs outside the card. The card's anchored edge stays on ``corner``.
  func panelFrame(size: CGSize, margin: EdgeInsets) -> CGRect {
    let x = corner.x - margin.leading
    switch direction {
    case .down:
      return CGRect(
        x: x, y: corner.y + margin.top - size.height, width: size.width, height: size.height)
    case .up:
      return CGRect(x: x, y: corner.y - margin.bottom, width: size.width, height: size.height)
    }
  }
}
