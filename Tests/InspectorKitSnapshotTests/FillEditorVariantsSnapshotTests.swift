// FillEditorVariantsSnapshotTests.swift — InspectorKitSnapshotTests
//
// Pins `FillEditorColor` and `FillEditorGradient` pixel-for-pixel to their Sketch master
// exports (the design export / `— Gradient@2x.png`),
// seeded the same way as the Image variant — see FillEditorImageSnapshotTests.swift and
// FillEditorSnapshotHarness.swift for the pipeline and its rationale.

#if os(macOS)
import AppKit
import InspectorKit
import SnapshotTesting
import SwiftUI
import Testing

@MainActor @Suite struct FillEditorVariantsSnapshotTests {

  @Test func fillEditorColor() throws {
    // The Sketch master shows the Custom/Variables source switch (hidden by default in
    // the component until variables exist) — pass options so the pixels keep matching.
    let card = FillEditorColor(
      sourceOptions: ["Custom", "Variables"], panel: FillEditorColorFixtures.panel())

    let image = try #require(
      FillEditorSnapshotHarness.snapshot(card, cardSize: CGSize(width: 288, height: 436)))
    assertSnapshot(
      of: image,
      as: .image(precision: 0.98, perceptualPrecision: 0.98),
      named: "fill-editor-color")
  }

  @Test func fillEditorGradient() throws {
    let card = FillEditorGradient(
      stops: FillEditorGradientFixtures.stops(),
      sourceOptions: ["Custom", "Variables"],
      panel: FillEditorColorFixtures.panel()
    )

    let image = try #require(
      FillEditorSnapshotHarness.snapshot(card, cardSize: CGSize(width: 288, height: 484)))
    // Pixel precision is 0.975 (not the family's usual 0.98) — this card carries the most
    // text per canvas pixel of the three variants, and Sketch-vs-CoreText glyph
    // rasterization noise alone measures ~2.04%. Verified 2026-07-06 via the snapdiff
    // regional map: gradients, stops, knobs, pills, and every frame are pixel-aligned;
    // the entire remainder is sub-pixel glyph antialiasing. Do not widen further —
    // a structural regression (a missing control) costs well over 0.5%.
    assertSnapshot(
      of: image,
      as: .image(precision: 0.975, perceptualPrecision: 0.98),
      named: "fill-editor-gradient")
  }
}
#endif
