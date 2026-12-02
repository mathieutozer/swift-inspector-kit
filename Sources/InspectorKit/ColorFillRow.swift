import DesignSystem
import SwiftUI

/// A sleek custom toggle matching the reference style.
public struct SleekToggle: View {
  let label: String?
  @Binding var isOn: Bool
  @Environment(\.design) var ds

  public init(_ label: String? = nil, isOn: Binding<Bool>) {
    self.label = label
    self._isOn = isOn
  }

  public var body: some View {
    HStack(spacing: ds.spacing.xs) {
      Capsule()
        .fill(isOn ? ds.colors.accent : ds.colors.inspectorFieldBorder)
        .frame(width: 20, height: 12)
        .overlay(
          Circle()
            .fill(Color.white)
            .frame(width: 8, height: 8)
            .offset(x: isOn ? 4 : -4)
        )
        .onTapGesture {
          withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
            isOn.toggle()
          }
        }

      if let label = label {
        Text(label)
          .font(.system(size: 9))
          .foregroundStyle(ds.colors.textSecondary)
      }
    }
  }
}

/// A circular checkerboard quadrant icon to represent opacity/transparency.
struct CheckerboardIcon: View {
  @Environment(\.design) var ds

  var body: some View {
    ZStack {
      Circle()
        .stroke(ds.colors.textSecondary, lineWidth: 1)
        .frame(width: 10, height: 10)
      Circle()
        .trim(from: 0.0, to: 0.25)
        .fill(ds.colors.textSecondary)
        .frame(width: 10, height: 10)
        .rotationEffect(.degrees(-45))
      Circle()
        .trim(from: 0.5, to: 0.75)
        .fill(ds.colors.textSecondary)
        .frame(width: 10, height: 10)
        .rotationEffect(.degrees(-45))
    }
    .frame(width: 12, height: 12)
  }
}

/// A premium color fill row component matching shot1.png.
/// Shows toggle, circular color preview (with selection ring), hex input, and opacity input.
public struct ColorFillRow: View {
  @Binding var isOn: Bool
  @Binding var color: Color
  @Binding var opacity: Int
  @Binding var isSelected: Bool
  let isWellOnly: Bool
  let onWellTap: (() -> Void)?

  @Environment(\.design) var ds
  @State private var hexString: String = ""
  @FocusState private var isHexFocused: Bool

  /// When `onWellTap` is provided, tapping the round well selects it and calls the closure
  /// instead of opening the system color panel — the hook for presenting a custom fill
  /// editor (see `FillEditorImage`).
  public init(
    isOn: Binding<Bool>,
    color: Binding<Color>,
    opacity: Binding<Int>,
    isSelected: Binding<Bool>,
    isWellOnly: Bool = false,
    onWellTap: (() -> Void)? = nil
  ) {
    self._isOn = isOn
    self._color = color
    self._opacity = opacity
    self._isSelected = isSelected
    self.isWellOnly = isWellOnly
    self.onWellTap = onWellTap
  }

  /// Convenience initializer for simple inline color wells.
  public init(
    color: Binding<Color>,
    isWellOnly: Bool = true,
    onWellTap: (() -> Void)? = nil
  ) {
    self._isOn = .constant(true)
    self._color = color
    self._opacity = .constant(100)
    self._isSelected = .constant(false)
    self.isWellOnly = isWellOnly
    self.onWellTap = onWellTap
  }

  public var body: some View {
    if isWellOnly {
      Circle()
        .fill(color == .clear ? ds.colors.inspectorFieldBackground : color.opacity(Double(opacity) / 100.0))
        .frame(width: ds.spacing.inspectorWellSize, height: ds.spacing.inspectorWellSize)
        .overlay(
          Circle()
            .stroke(color == .clear ? ds.colors.textSecondary.opacity(0.4) : ds.colors.accent, lineWidth: color == .clear ? 1.0 : 1.5)
            .padding(color == .clear ? 0 : -3)
            .opacity(color == .clear ? 1 : (isSelected ? 1 : 0))
        )
        .contentShape(Circle())
        .onTapGesture {
          isSelected = true
          isOn = true
          onWellTap?()
        }
        .overlay {
          if onWellTap == nil {
            ColorPicker("", selection: $color)
              .labelsHidden()
              .opacity(0.015)
              .frame(
                width: ds.spacing.inspectorWellSize + 4, height: ds.spacing.inspectorWellSize + 4)
              .onChange(of: color) { _, _ in
                isOn = true
              }
          }
        }
    } else {
      HStack(spacing: ds.spacing.sm) {
        // 1. Sleek Toggle Switch
        SleekToggle(isOn: $isOn)

        // 2. Circular Color Preview with Selection Border
        Circle()
          .fill(color.opacity(Double(opacity) / 100.0))
          .frame(width: ds.spacing.inspectorWellSize, height: ds.spacing.inspectorWellSize)
          .overlay(
            Circle()
              .stroke(ds.colors.accent, lineWidth: 1.5)
              .padding(-3)
              .opacity(isSelected ? 1 : 0)
          )
          .contentShape(Circle())
          .onTapGesture {
            isSelected = true
            onWellTap?()
          }
          .overlay {
            if onWellTap == nil {
              ColorPicker("", selection: $color)
                .labelsHidden()
                .opacity(0.015)
                .frame(
                  width: ds.spacing.inspectorWellSize + 4, height: ds.spacing.inspectorWellSize + 4)
            }
          }

        // 3. Hex Value Field
        HStack(spacing: ds.spacing.xs) {
          Text("#")
            .font(ds.typography.inspectorText)
            .foregroundStyle(ds.colors.textTertiary)
          
          TextField("", text: $hexString)
            .textFieldStyle(.plain)
            .font(ds.typography.body.weight(.medium))
            .foregroundStyle(ds.colors.textPrimary)
            .focused($isHexFocused)
            .onSubmit {
              commitHex()
            }
            .onChange(of: isHexFocused) { _, focused in
              if !focused {
                commitHex()
              }
            }
        }
        .padding(.horizontal, ds.spacing.inspectorFieldHorizontalPadding)
        .padding(.vertical, ds.spacing.inspectorFieldVerticalPadding)
        .background(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .fill(ds.colors.inspectorFieldBackground)
        )
        .overlay(
          RoundedRectangle(cornerRadius: ds.radius.inspectorFieldCornerRadius)
            .strokeBorder(
              isHexFocused ? ds.colors.accent : Color.clear,
              lineWidth: isHexFocused ? 1.5 : 0.0
            )
        )
        .frame(width: 110)

        // 4. Opacity Stepper Field
        DragStepperField(value: $opacity, range: 0...100, suffix: "%") {
          CheckerboardIcon()
        }
      }
      .onAppear {
        hexString = hexFromColor(color)
      }
      .onChange(of: color) { _, newColor in
        if !isHexFocused {
          hexString = hexFromColor(newColor)
        }
      }
    }
  }

  private func commitHex() {
    let cleanHex = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
    let parsedColor = colorFromHex(cleanHex)
    if parsedColor != .clear {
      color = parsedColor
    }
    hexString = hexFromColor(color)
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var isOn = true
    @State private var color = Color.blue
    @State private var opacity = 100
    @State private var isSelected = true

    var body: some View {
      ColorFillRow(
        isOn: $isOn,
        color: $color,
        opacity: $opacity,
        isSelected: $isSelected
      )
      .padding()
      .frame(width: 320)
    }
  }
  return PreviewContainer()
}
