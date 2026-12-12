import DesignSystem
import SwiftUI

/// The chromeless stepper's size, which a field holding one fits itself around.
enum InspectorStepperMetrics {
  /// The two chevrons' combined height.
  static let height: CGFloat = 20
}

/// A chromeless stepper — vertical ^ / v chevrons without any bezel.
///
/// ## Why not style the native `Stepper`?
///
/// On macOS `SwiftUI.Stepper` is backed by `NSStepper`. `NSStepper` has no public
/// `isBordered = false` / bezel-less style, no `bezelStyle`, and its segment
/// background is drawn in private `_NSStepperCell`. Introspecting via
/// `NSViewRepresentable` and walking the view hierarchy to hide sublayers is
/// fragile and breaks across OS releases. SwiftUI's `.buttonStyle` modifiers
/// don't propagate into the AppKit backing view either, so we cannot strip the
/// chrome.
///
/// This component re-implements the *behaviour* of `Stepper` in pure SwiftUI:
/// - `Binding<Value>` with optional `ClosedRange` clamping (same as `Stepper(..., in:)`)
/// - Configurable `step` (same as `Stepper(..., step:)`)
/// - `onEditingChanged` callback on press/release
/// - Continuous autorepeat on long-press with acceleration (mirrors `NSStepper`)
/// - Disabled appearance at bounds, keyboard/accessibility support
/// - No background, border, or shadow — just two chevrons whose tint reacts to
///   hover/press.
///
/// ```swift
/// InspectorStepper(value: $count, in: 0...100, step: 1)
/// InspectorStepper(value: $opacity, in: 0...1, step: 0.05)
/// ```
public struct InspectorStepper<Value>: View where Value: Comparable & Strideable, Value.Stride: Comparable & SignedNumeric {
  @Binding var value: Value
  var range: ClosedRange<Value>?
  var step: Value.Stride
  var onEditingChanged: ((Bool) -> Void)?

  @Environment(\.design) var ds
  @Environment(\.isEnabled) private var isEnabled

  @State private var incrementHover = false
  @State private var decrementHover = false
  @State private var incrementPressed = false
  @State private var decrementPressed = false
  @State private var repeatTask: Task<Void, Never>?

  // MARK: - Public init (generic)

  /// Creates a chromeless stepper.
  /// - Parameters:
  ///   - value: Bound value.
  ///   - range: Optional clamping range (same as SwiftUI `Stepper`).
  ///   - step: Increment size (same as SwiftUI `Stepper`).
  ///   - onEditingChanged: Called with `true` on press, `false` on release.
  public init(
    value: Binding<Value>,
    in range: ClosedRange<Value>? = nil,
    step: Value.Stride,
    onEditingChanged: ((Bool) -> Void)? = nil
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.onEditingChanged = onEditingChanged
  }

  // MARK: - Body

  public var body: some View {
    VStack(spacing: 0) {
      chevronButton(
        systemName: "chevron.up",
        isHovered: incrementHover,
        isPressed: incrementPressed,
        isEnabled: canIncrement,
        accessibilityLabel: "Increment",
        onHoverChange: { incrementHover = $0 },
        onPressChange: handleIncrementPress
      )
      chevronButton(
        systemName: "chevron.down",
        isHovered: decrementHover,
        isPressed: decrementPressed,
        isEnabled: canDecrement,
        accessibilityLabel: "Decrement",
        onHoverChange: { decrementHover = $0 },
        onPressChange: handleDecrementPress
      )
    }
    .frame(width: 12, height: InspectorStepperMetrics.height)
    .contentShape(Rectangle())
    // Accessibility – mirrors SwiftUI.Stepper adjustable behavior
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(accessibilityLabel)
    .accessibilityValue(accessibilityValueDescription)
    .accessibilityAdjustableAction { direction in
      switch direction {
      case .increment: if canIncrement { increment() }
      case .decrement: if canDecrement { decrement() }
      @unknown default: break
      }
    }
    .onDisappear { stopRepeat() }
  }

  // MARK: - Increment / Decrement

  private var canIncrement: Bool {
    guard isEnabled else { return false }
    guard let r = range else { return true }
    return value < r.upperBound
  }

  private var canDecrement: Bool {
    guard isEnabled else { return false }
    guard let r = range else { return true }
    return value > r.lowerBound
  }

  private func increment() {
    var newValue = value.advanced(by: step)
    if let r = range {
      if newValue > r.upperBound { newValue = r.upperBound }
      if newValue < r.lowerBound { newValue = r.lowerBound }
    }
    value = newValue
  }

  private func decrement() {
    var newValue = value.advanced(by: -step)
    if let r = range {
      if newValue < r.lowerBound { newValue = r.lowerBound }
      if newValue > r.upperBound { newValue = r.upperBound }
    }
    value = newValue
  }

  // MARK: - Press handling + autorepeat

  private func handleIncrementPress(_ pressed: Bool) {
    incrementPressed = pressed
    if pressed {
      onEditingChanged?(true)
      if canIncrement { increment() }
      startRepeat(isIncrement: true)
    } else {
      stopRepeat()
      onEditingChanged?(false)
    }
  }

  private func handleDecrementPress(_ pressed: Bool) {
    decrementPressed = pressed
    if pressed {
      onEditingChanged?(true)
      if canDecrement { decrement() }
      startRepeat(isIncrement: false)
    } else {
      stopRepeat()
      onEditingChanged?(false)
    }
  }

  private func startRepeat(isIncrement: Bool) {
    stopRepeat()
    repeatTask = Task { @MainActor in
      // Initial delay mirrors NSStepper ~0.35s
      try? await Task.sleep(nanoseconds: 350_000_000)
      guard !Task.isCancelled else { return }
      var interval: UInt64 = 120_000_000 // 120ms
      while !Task.isCancelled {
        // stop if we hit the bound
        if isIncrement {
          guard canIncrement else { break }
          increment()
        } else {
          guard canDecrement else { break }
          decrement()
        }
        try? await Task.sleep(nanoseconds: interval)
        // accelerate toward 35ms
        if interval > 35_000_000 {
          interval = UInt64(max(Int64(interval) - 12_000_000, 35_000_000))
        }
      }
    }
  }

  private func stopRepeat() {
    repeatTask?.cancel()
    repeatTask = nil
  }

  // MARK: - Accessibility helpers

  private var accessibilityLabel: String {
    "Stepper"
  }

  private var accessibilityValueDescription: String {
    "\(value)"
  }

  // MARK: - Chevron button builder

  private func chevronButton(
    systemName: String,
    isHovered: Bool,
    isPressed: Bool,
    isEnabled: Bool,
    accessibilityLabel: String,
    onHoverChange: @escaping (Bool) -> Void,
    onPressChange: @escaping (Bool) -> Void
  ) -> some View {
    let tint: Color = {
      if !isEnabled || !self.isEnabled { return ds.colors.textQuaternary }
      if isPressed { return ds.colors.textPrimary }
      if isHovered { return ds.colors.textPrimary }
      return ds.colors.textSecondary
    }()

    return Button(action: {}) {
      Image(systemName: systemName)
        .font(.system(size: 7, weight: .heavy, design: .rounded))
        .foregroundStyle(tint)
        .frame(width: 12, height: 9)
        .contentShape(Rectangle())
    }
    .buttonStyle(PressTrackingButtonStyle(onPressChange: onPressChange))
    .disabled(!isEnabled)
    .accessibilityHidden(true)
    .onHover { hovering in
      onHoverChange(hovering)
    }
  }
}

// MARK: - Press tracking button style

private struct PressTrackingButtonStyle: ButtonStyle {
  var onPressChange: (Bool) -> Void

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .opacity(configuration.isPressed ? 0.8 : 1.0)
      .background(Color.clear)
      .onChange(of: configuration.isPressed) { _, newValue in
        onPressChange(newValue)
      }
  }
}

// MARK: - Convenience inits for common value types
// NOTE: These directly assign stored properties to avoid infinite recursion
// that occurs when an extension init calls `self.init` with the same signature.

extension InspectorStepper where Value == Int {
  /// Int convenience with default `step = 1`.
  public init(
    value: Binding<Int>,
    in range: ClosedRange<Int>? = nil,
    step: Int = 1,
    onEditingChanged: ((Bool) -> Void)? = nil
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.onEditingChanged = onEditingChanged
  }

  /// Int convenience with non-optional range (mirrors SwiftUI `Stepper` signature).
  public init(
    value: Binding<Int>,
    in range: ClosedRange<Int>,
    step: Int = 1,
    onEditingChanged: ((Bool) -> Void)? = nil
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.onEditingChanged = onEditingChanged
  }
}

extension InspectorStepper where Value == Double {
  /// Double convenience with default `step = 1`.
  public init(
    value: Binding<Double>,
    in range: ClosedRange<Double>? = nil,
    step: Double = 1,
    onEditingChanged: ((Bool) -> Void)? = nil
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.onEditingChanged = onEditingChanged
  }

  /// Double convenience with non-optional range.
  public init(
    value: Binding<Double>,
    in range: ClosedRange<Double>,
    step: Double = 1,
    onEditingChanged: ((Bool) -> Void)? = nil
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.onEditingChanged = onEditingChanged
  }
}

extension InspectorStepper where Value == CGFloat {
  public init(
    value: Binding<CGFloat>,
    in range: ClosedRange<CGFloat>? = nil,
    step: CGFloat = 1,
    onEditingChanged: ((Bool) -> Void)? = nil
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.onEditingChanged = onEditingChanged
  }

  public init(
    value: Binding<CGFloat>,
    in range: ClosedRange<CGFloat>,
    step: CGFloat = 1,
    onEditingChanged: ((Bool) -> Void)? = nil
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.onEditingChanged = onEditingChanged
  }
}

// MARK: - Previews

#Preview("InspectorStepper - Int") {
  struct Demo: View {
    @State var count = 5
    @State var bounded = 0
    @State var isEditing = false
    var body: some View {
      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Text("Count: \(count)").monospacedDigit()
          InspectorStepper(value: $count, step: 1)
        }
        HStack {
          Text("Bounded 0...10: \(bounded)").monospacedDigit()
          InspectorStepper(value: $bounded, in: 0...10, step: 1) { editing in
            isEditing = editing
          }
          Text(isEditing ? "editing" : "idle")
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        Text("No chrome – hover to see tint change, hold to autorepeat")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      .padding()
      .frame(width: 260)
    }
  }
  return Demo()
}

#Preview("InspectorStepper - Double & disabled") {
  struct Demo: View {
    @State var opacity = 0.5
    @State var disabled = 3
    var body: some View {
      VStack(alignment: .leading, spacing: 16) {
        HStack {
          Text(String(format: "Opacity %.2f", opacity))
          InspectorStepper(value: $opacity, in: 0...1, step: 0.05)
        }
        HStack {
          Text("Disabled: \(disabled)")
          InspectorStepper(value: $disabled, in: 0...10, step: 1)
            .disabled(true)
        }
      }
      .padding()
      .frame(width: 260)
    }
  }
  return Demo()
}

#Preview("InspectorStepper - in pill") {
  struct Demo: View {
    @State var w = 128
    /// The platform's control-well color, for the preview chrome only.
    var previewControlBackground: Color {
      #if os(macOS)
        Color(nsColor: .controlBackgroundColor)
      #else
        Color(uiColor: .secondarySystemBackground)
      #endif
    }

    var body: some View {
      HStack(spacing: 4) {
        Text("W").font(.system(size: 11)).foregroundStyle(.secondary)
        Spacer()
        Text("\(w)").font(.system(size: 12, weight: .semibold, design: .monospaced))
        InspectorStepper(value: $w, in: 1...4096, step: 1)
      }
      .padding(.horizontal, 8)
      .padding(.vertical, 3)
      .frame(width: 140, height: 22)
      .background(RoundedRectangle(cornerRadius: 6).fill(previewControlBackground))
      .padding()
    }
  }
  return Demo()
}
