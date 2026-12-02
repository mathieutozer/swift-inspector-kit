import DesignSystem
import SwiftUI

/// A horizontal scrolling picker for standard aspect ratios, displaying visual cards with wireframes.
public struct VisualAspectPicker: View {
  @Binding public var selection: String
  /// The tiles: `(value, caption, width ÷ height)`.
  public let options: [(String, String, Double)]
  @Environment(\.design) var ds

  /// The standard film/print aspects: 16:9, 4:3, 3:2, 1:1, 2:3, 21:9.
  nonisolated public static let standardOptions: [(String, String, Double)] = [
    ("16:9", "widescreen", 16.0 / 9.0),
    ("4:3", "standard", 4.0 / 3.0),
    ("3:2", "35mm film", 3.0 / 2.0),
    ("1:1", "square", 1.0),
    ("2:3", "portrait", 2.0 / 3.0),
    ("21:9", "ultra-wide", 21.0 / 9.0)
  ]

  public init(selection: Binding<String>) {
    self.init(selection: selection, options: Self.standardOptions)
  }

  /// A picker over custom tiles, each `(value, caption, width ÷ height)`.
  public init(selection: Binding<String>, options: [(String, String, Double)]) {
    self._selection = selection
    self.options = options
  }
  
  public var body: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      InspectorRow {
        ForEach(options, id: \.0) { option in
          let isSelected = selection == option.0
          Button {
            selection = option.0
          } label: {
            VStack(spacing: 4) {
              ZStack {
                RoundedRectangle(cornerRadius: 2)
                  .stroke(isSelected ? Color.white : ds.colors.textSecondary, lineWidth: 1.2)
                  .frame(
                    width: option.2 >= 1.0 ? 22 : 22 * option.2,
                    height: option.2 >= 1.0 ? 22 / option.2 : 22
                  )
              }
              .frame(width: 28, height: 28)
              
              Text(option.0)
                .font(.system(size: 8, weight: .bold))
              
              Text(option.1)
                .font(.system(size: 7))
                .foregroundStyle(isSelected ? Color.white.opacity(0.8) : ds.colors.textTertiary)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .frame(width: 58, height: 60)
            .background(
              RoundedRectangle(cornerRadius: 6)
                .fill(isSelected ? ds.colors.accent : ds.colors.inspectorFieldBackground)
            )
            .foregroundStyle(isSelected ? Color.white : ds.colors.textPrimary)
          }
          .buttonStyle(.plain)
        }
      }
      .padding(.vertical, 2)
    }
  }
}
