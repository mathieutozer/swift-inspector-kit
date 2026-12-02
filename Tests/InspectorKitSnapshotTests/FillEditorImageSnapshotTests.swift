// FillEditorImageSnapshotTests.swift — InspectorKitSnapshotTests
//
// Pins `FillEditorImage` pixel-for-pixel to the Sketch master export at
// the design export. The reference was seeded from
// that export (copied into `__Snapshots__/`), so this test starts failing and passes when
// the SwiftUI implementation matches the design within a small perceptual tolerance for
// font antialiasing.
//
// Canvas geometry: the Sketch export is 348×426pt @2x — the 288×366 card plus the shadow
// bleed (blur 30, y-offset 8 → margins left/right 30, top 22, bottom 38). The hosted view
// reproduces exactly that: a clear 348×426 canvas with the card's top-left at (30, 22).
//
// Determinism notes:
//  - The DS `accent` defaults to `.accentColor`, which follows the *user's* system accent —
//    nondeterministic across machines. The design's accent is #0088FF; the test pins it via
//    a theme override.
//  - Light appearance is forced (`.aqua`), and rendering happens at an explicit 2× scale
//    into an offscreen bitmap so the machine's display scale is irrelevant.
//
// Re-record (after intentional changes): SNAPSHOT_TESTING_RECORD=all swift test
// — but for design-driven changes prefer re-exporting from the Sketch master so the
// design file stays the source of truth.

#if os(macOS)
import AppKit
import DesignSystem
import InspectorKit
import SnapshotTesting
import SwiftUI
import Testing

@MainActor @Suite struct FillEditorImageSnapshotTests {

  @Test func fillEditorImage() throws {
    let card = FillEditorImage(
      fillMode: "Fill",
      blendMode: "Normal",
      opacity: 100,
      libraryName: "Global Images",
      thumbnails: FillEditorImageFixtures.thumbnails(),
      selectedThumbIndex: 0
    )

    let image = try #require(
      FillEditorSnapshotHarness.snapshot(card, cardSize: CGSize(width: 288, height: 366)))
    assertSnapshot(
      of: image,
      as: .image(precision: 0.98, perceptualPrecision: 0.98),
      named: "fill-editor-image")
  }
}
#endif
