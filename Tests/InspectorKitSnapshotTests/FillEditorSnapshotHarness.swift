// FillEditorSnapshotHarness.swift — InspectorKitSnapshotTests
//
// Shared render pipeline for pinning fill-editor popovers to their Sketch master exports.
// See FillEditorImageSnapshotTests.swift for the full story of why each piece exists; in
// short:
//  - `ImageRenderer` skips AppKit-backed views and `NSHostingView.cacheDisplay` without a
//    window mirrors CG drop shadows, so rendering goes through an offscreen (never shown)
//    `NSWindow` and `CALayer.render(in:)`.
//  - CG shadow parameters live in the context's BASE space: flipped and in pixels. The
//    canvas therefore applies the popover shadow with y negated and both radius and y
//    premultiplied by the render scale.
//  - The DS accent defaults to the machine's system accent; the design's #0088FF is
//    pinned via an injected theme. Light appearance is pinned at the window AND at draw
//    time (dynamic NSColors resolve while drawing).
//
// Canvas geometry: every Sketch export is the card plus the artboard shadow bleed
// (blur 30, y-offset 8) — margins left/right 30, top 22, bottom 38 — so the canvas is
// card size + 60×60 with the card's top-left at (30, 22).

#if os(macOS)
import AppKit
import DesignSystem
import InspectorKit
import SnapshotTesting
import SwiftUI

@MainActor
enum FillEditorSnapshotHarness {

  /// AppKit's font smoothing (stem darkening) thickens NSTextField glyphs; Sketch renders
  /// text without it, so the drag-stepper values and hex field read bolder than the
  /// reference. Disable it for the test process before anything draws. Runs once.
  private static let disableFontSmoothing: Void = {
    UserDefaults.standard.set(0, forKey: "AppleFontSmoothing")
  }()

  /// The design's accent (#0088FF), pinned so snapshots don't follow the machine's
  /// system accent color.
  static var pinnedDesign: DesignSystem {
    DesignSystem(
      id: "snapshot",
      name: "Snapshot",
      colors: DesignColors(accent: Color(red: 0, green: 136 / 255, blue: 1)),
      typography: .macOS,
      spacing: .macOS,
      radius: .macOS,
      shadows: .macOS
    )
  }

  /// Wraps a fill-editor card in the Sketch export's canvas: shadow bleed margins with
  /// the card at (30, 22), shadow parameters adjusted for the offscreen base space.
  static func canvas<V: View>(_ card: V, cardSize: CGSize, scale: CGFloat) -> some View {
    ZStack(alignment: .topLeading) {
      Color.clear
      card
        .environment(\.design, pinnedDesign)
        // The references are the classic look; the fluid one (macOS 26+) isn't recorded yet.
        .inspectorStyle(.classic)
        .compositingGroup()
        .shadow(
          color: FillEditorImage.popoverShadow.color,
          radius: FillEditorImage.popoverShadow.radius * scale,
          y: -FillEditorImage.popoverShadow.y * scale)
        .offset(x: 30, y: 22)
    }
    .frame(width: cardSize.width + 60, height: cardSize.height + 60)
    .environment(\.colorScheme, .light)
  }

  /// Renders SwiftUI content into a bitmap at an explicit scale via an offscreen window
  /// and `CALayer.render(in:)` — see the file header for why the obvious alternatives
  /// produce wrong pixels.
  static func render<V: View>(_ content: V, size: CGSize, scale: CGFloat) -> NSImage? {
    _ = disableFontSmoothing
    let host = NSHostingView(rootView: content)
    host.frame = NSRect(origin: .zero, size: size)
    let window = NSWindow(
      contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.appearance = NSAppearance(named: .aqua)
    window.colorSpace = .sRGB
    window.isReleasedWhenClosed = false
    window.contentView = host
    host.wantsLayer = true
    host.layoutSubtreeIfNeeded()
    // One run-loop turn so SwiftUI `onAppear` runs and AppKit-backed fields (the drag
    // stepper's NSTextField) commit their content before capture.
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
    host.layoutSubtreeIfNeeded()
    host.displayIfNeeded()

    guard
      let space = CGColorSpace(name: CGColorSpace.sRGB),
      let context = CGContext(
        data: nil,
        width: Int(size.width * scale),
        height: Int(size.height * scale),
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: space,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
      let layer = host.layer
    else { return nil }
    // `CALayer.render(in:)` draws with a bottom-left origin here; pre-flip so the image
    // comes out in screen orientation.
    context.translateBy(x: 0, y: size.height * scale)
    context.scaleBy(x: scale, y: -scale)
    NSAppearance(named: .aqua)?.performAsCurrentDrawingAppearance {
      layer.render(in: context)
    }
    guard let cg = context.makeImage() else { return nil }
    return NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
  }

  /// Full pipeline: canvas → 2× render → NSImage sized in pixels.
  static func snapshot<V: View>(_ card: V, cardSize: CGSize) -> NSImage? {
    let scale: CGFloat = 2
    let canvasSize = CGSize(width: cardSize.width + 60, height: cardSize.height + 60)
    return render(canvas(card, cardSize: cardSize, scale: scale), size: canvasSize, scale: scale)
  }
}
#endif
