import DesignSystem
import SwiftUI

/// A full-bleed media preview: content fills its container edge-to-edge, with an optional
/// bottom-scrim overlay slot for name/tags/actions. No border, no corner radius, no card
/// treatment of its own — meant to sit inside a container that owns whatever outer
/// rounding/clipping it wants (e.g. a sheet's own corner radius clips this view's corners).
///
/// ```swift
/// InspectorMediaPreview { Image(nsImage: preview) }
/// InspectorMediaPreview {
///   Image(nsImage: preview)
/// } overlay: {
///   Text("Whimsical Watercolor").foregroundStyle(.white)
/// }
/// ```
public struct InspectorMediaPreview<Content: View>: View {
  private let content: Content
  private let overlay: AnyView?

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
    self.overlay = nil
  }

  public init<O: View>(@ViewBuilder content: () -> Content, @ViewBuilder overlay: () -> O) {
    self.content = content()
    self.overlay = AnyView(overlay())
  }

  public var body: some View {
    ZStack(alignment: .bottom) {
      content
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()

      if let overlay {
        VStack(spacing: 0) {
          Spacer()
          overlay
        }
        .background(
          LinearGradient(
            colors: [Color.black.opacity(0.75), Color.black.opacity(0)],
            startPoint: .bottom, endPoint: .top)
        )
      }
    }
    .background(Color.black)
  }
}

#Preview {
  InspectorMediaPreview {
    LinearGradient(colors: [.purple, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
  } overlay: {
    Text("Whimsical Watercolor")
      .font(.system(size: 14, weight: .semibold))
      .foregroundStyle(.white)
      .padding(12)
  }
  .frame(width: 320, height: 220)
}
