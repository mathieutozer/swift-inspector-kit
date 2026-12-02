#if canImport(AppKit)
  import AppKit
#endif
#if canImport(UIKit)
  import UIKit
#endif
import SwiftUI

#if os(macOS)
  /// The platform's bitmap image type — `NSImage` on macOS, `UIImage` elsewhere.
  ///
  /// InspectorKit's public API traffics in already-decoded images (thumbnails, chips)
  /// rather than SwiftUI `Image` values, because callers reuse them for sampling and
  /// caching. This alias lets one signature serve both platforms.
  public typealias InspectorImage = NSImage
#else
  /// The platform's bitmap image type — `NSImage` on macOS, `UIImage` elsewhere.
  ///
  /// InspectorKit's public API traffics in already-decoded images (thumbnails, chips)
  /// rather than SwiftUI `Image` values, because callers reuse them for sampling and
  /// caching. This alias lets one signature serve both platforms.
  public typealias InspectorImage = UIImage
#endif

extension Image {
  /// Wraps a platform image, hiding the `Image(nsImage:)` / `Image(uiImage:)` split.
  init(inspectorImage: InspectorImage) {
    #if os(macOS)
      self.init(nsImage: inspectorImage)
    #else
      self.init(uiImage: inspectorImage)
    #endif
  }
}

extension InspectorImage {
  /// Renders a bitmap of `size` by drawing into a Core Graphics context.
  ///
  /// The two platforms disagree about both the renderer (`NSImage(size:flipped:)` vs
  /// `UIGraphicsImageRenderer`) and the y-axis, so this normalizes on a top-left
  /// origin — matching UIKit — and leaves callers with plain CG drawing code.
  static func drawn(
    size: CGSize,
    _ body: @escaping (CGContext, CGRect) -> Void
  ) -> InspectorImage {
    #if os(macOS)
      return NSImage(size: size, flipped: true) { rect in
        guard let context = NSGraphicsContext.current?.cgContext else { return false }
        body(context, rect)
        return true
      }
    #else
      return UIGraphicsImageRenderer(size: size).image { context in
        body(context.cgContext, CGRect(origin: .zero, size: size))
      }
    #endif
  }
}
