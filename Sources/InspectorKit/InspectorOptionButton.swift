import DesignSystem
import SwiftUI

/// A generic, selectable option card button used for grids or picker-style layouts in the inspector panel.
public struct InspectorOptionButton: View {
  let title: String
  let icon: String?
  let image: Image?
  let isSelected: Bool
  let action: () -> Void
  
  @Environment(\.design) var ds
  @Environment(\.inspectorStyle) private var style

  // SF Symbol Initializer
  public init(
    _ title: String,
    icon: String,
    isSelected: Bool,
    action: @escaping () -> Void
  ) {
    self.title = title
    self.icon = icon
    self.image = nil
    self.isSelected = isSelected
    self.action = action
  }

  // Custom Image Initializer
  public init(
    _ title: String,
    image: Image,
    isSelected: Bool,
    action: @escaping () -> Void
  ) {
    self.title = title
    self.icon = nil
    self.image = image
    self.isSelected = isSelected
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      VStack(spacing: 4) {
        if let image = image {
          image
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 16, height: 16)
        } else if let icon = icon {
          Image(systemName: icon)
            .font(.system(size: 14))
        }
        
        Text(title)
          .font(.system(size: 8, weight: .medium))
          .lineLimit(1)
          .minimumScaleFactor(0.8)
      }
      .frame(maxWidth: .infinity)
      .frame(height: 38)
      .padding(.vertical, 4)
      .inspectorChoice(
          .tile(ds.radius.inspectorFieldCornerRadius), isOn: isSelected,
          classic: isSelected ? ds.colors.accent : ds.colors.inspectorFieldBackground)
      .foregroundStyle(isSelected ? Color.white : ds.colors.textSecondary)
      .overlay(
        RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
          .stroke(
            isSelected || style.isFluid ? Color.clear : ds.colors.inspectorFieldBorder,
            lineWidth: 1)
      )
    }
    .inspectorPlainButtonStyle()
    .animation(style.isFluid ? InspectorFluid.quick : nil, value: isSelected)
  }
}

#Preview {
  HStack(spacing: 8) {
    InspectorOptionButton("Close-up", icon: "person.crop.square", isSelected: true) {}
    InspectorOptionButton("Wide Angle", icon: "arrow.up.left.and.down.right", isSelected: false) {}
  }
  .padding()
  .frame(width: 200)
}
