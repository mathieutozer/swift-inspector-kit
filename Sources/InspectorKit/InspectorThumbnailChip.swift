import DesignSystem
import SwiftUI

#if canImport(AppKit)
  import AppKit
#endif
#if canImport(UIKit)
  import UIKit
#endif

/// A thumbnail image-based chip representing an asset, entity, or item, with an optional hover-dismiss action.
public struct InspectorThumbnailChip: View {
  let label: String
  let image: InspectorImage?
  let placeholderIcon: String
  let onDismiss: (() -> Void)?

  @Environment(\.design) var ds
  @State private var isHovered = false

  public init(
    _ label: String,
    image: InspectorImage? = nil,
    placeholderIcon: String = "photo",
    onDismiss: (() -> Void)? = nil
  ) {
    self.label = label
    self.image = image
    self.placeholderIcon = placeholderIcon
    self.onDismiss = onDismiss
  }

  public init(
    _ label: String,
    imageName: String,
    placeholderIcon: String = "photo",
    onDismiss: (() -> Void)? = nil
  ) {
    self.label = label
    #if os(macOS)
      self.image = NSImage(named: imageName)
    #else
      self.image = UIImage(named: imageName)
    #endif
    self.placeholderIcon = placeholderIcon
    self.onDismiss = onDismiss
  }

  public var body: some View {
    VStack(spacing: 2) {
      if let image = image {
        Image(inspectorImage: image)
          .resizable()
          .aspectRatio(contentMode: .fill)
          .frame(width: 42, height: 42)
          .clipShape(RoundedRectangle(cornerRadius: ds.radius.inspectorThumbnailCornerRadius))
          .overlay(alignment: .topTrailing) {
            if let onDismiss = onDismiss {
              Button(action: onDismiss) {
                Image(systemName: "xmark.circle.fill")
                  .font(.system(size: 10, weight: .medium))
                  .foregroundStyle(Color.white, Color.black.opacity(0.5))
              }
              .buttonStyle(.plain)
              .opacity(isHovered ? 1.0 : 0.0)
            }
          }
      } else {
        ZStack {
          RoundedRectangle(cornerRadius: ds.radius.inspectorThumbnailCornerRadius)
            .fill(ds.colors.accent.opacity(0.15))
            .frame(width: 42, height: 42)
          Image(systemName: placeholderIcon)
            .font(.system(size: 14))
            .foregroundStyle(ds.colors.accent)
        }
        .overlay(alignment: .topTrailing) {
          if let onDismiss = onDismiss {
            Button(action: onDismiss) {
              Image(systemName: "xmark.circle.fill")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(ds.colors.textSecondary, Color.black.opacity(0.05))
            }
            .buttonStyle(.plain)
            .opacity(isHovered ? 1.0 : 0.0)
            .padding(2)
          }
        }
      }

      Text(label)
        .font(ds.typography.inspectorText)
        .foregroundStyle(ds.colors.textPrimary)
        .lineLimit(1)
        .truncationMode(.tail)
        .frame(width: 55)
    }
    .padding(2)
    .contentShape(Rectangle())
    .onHover { isOver in
      if onDismiss != nil {
        withAnimation(.easeInOut(duration: 0.15)) {
          isHovered = isOver
        }
      }
    }
  }
}

#Preview {
  HStack(spacing: 12) {
    InspectorThumbnailChip("Forest Floor", placeholderIcon: "mappin.and.ellipse") {
      print("Dismissed")
    }
    
    InspectorThumbnailChip("Ada", placeholderIcon: "person.fill") {
      print("Dismissed")
    }
  }
  .padding()
}
