import DesignSystem
import SwiftUI
import XCTest

@testable import InspectorKit

/// The inspector's section titles and destructive buttons follow the Pencil spec.
@MainActor final class InspectorStyleTests: XCTestCase {
  private let ds = DesignSystem.macOS

  /// A section title is the spec's 11pt semibold: one step above the 10pt row labels, not the
  /// 13pt headline that dwarfed them.
  func testSectionTitlesAreSubheadlineSemibold() {
    XCTAssertEqual(
      InspectorSectionTitle.font(ds), ds.typography.subheadline.weight(.semibold))
  }

  /// An icon-only destructive button (a row's trash) is a quiet gray glyph with no fill, as in
  /// the spec's "InspectorButton / Destructive"; one with a label keeps its red warning.
  func testIconOnlyDestructiveButtonsAreQuiet() {
    let quiet = InspectorButtonStyle.palette(
      ds, isProminent: false, tint: nil, isDestructive: true, isIconOnly: true)
    XCTAssertEqual(quiet.background, .clear)
    XCTAssertEqual(quiet.foreground, ds.colors.textSecondary)

    let labeled = InspectorButtonStyle.palette(
      ds, isProminent: false, tint: nil, isDestructive: true, isIconOnly: false)
    XCTAssertEqual(labeled.background, Color.red.opacity(0.15))
    XCTAssertEqual(labeled.foreground, .red)

    let prominent = InspectorButtonStyle.palette(
      ds, isProminent: true, tint: nil, isDestructive: true, isIconOnly: true)
    XCTAssertEqual(prominent.background, .red)
    XCTAssertEqual(prominent.foreground, .white)

    let plain = InspectorButtonStyle.palette(
      ds, isProminent: false, tint: nil, isDestructive: false, isIconOnly: true)
    XCTAssertNotEqual(plain.background, .clear)
    XCTAssertEqual(plain.foreground, ds.colors.textPrimary)
  }
}

/// A chosen bead's glow stays small (FB-1544: the old 7pt halo bled past a sidebar row and was
/// clipped).
@MainActor final class InspectorChosenGlowTests: XCTestCase {
  func testChosenGlowIsSubtle() {
    XCTAssertLessThanOrEqual(InspectorFluid.chosenGlowOpacity, 0.3)
    XCTAssertLessThanOrEqual(InspectorFluid.chosenGlowRadius, 3)
  }

  /// Hosts reserve `chosenGlowReach` around a chosen control; it covers the blur and the drop.
  func testChosenGlowReachCoversBlurAndDrop() {
    XCTAssertEqual(
      InspectorStyle.chosenGlowReach,
      InspectorFluid.chosenGlowRadius * InspectorFluid.glow + InspectorFluid.chosenGlowDrop)
    XCTAssertLessThanOrEqual(InspectorStyle.chosenGlowReach, 4)
  }
}
