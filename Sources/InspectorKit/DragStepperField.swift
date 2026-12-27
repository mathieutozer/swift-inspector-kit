#if canImport(AppKit)
  import AppKit
#endif
import DesignSystem
import SwiftUI

/// A pill-shaped numeric field with a drag-to-scrub label.
///
/// Layout: `[label | value]` inside a rounded-rectangle pill.
/// - The label (e.g. "W", "H") shows a `resizeLeftRight` cursor on hover.
/// - Dragging the label horizontally increments/decrements the value.
/// - The value is always an editable text field — Tab moves between fields.
/// - When the label is empty, the entire pill supports drag-to-scrub.
/// - A scrub shows each new value at once but writes the binding at most once per frame
///   (`inspectorScrubWriteInterval`), skipping repeats, and writes the last value on release.
///   A host that watches the drag alongside the field (a `simultaneousGesture` bracketing the
///   scrub as one undo step) should close its bracket on the next main-actor turn after its
///   `onEnded`: SwiftUI ends the host's gesture first, and the field writes its last value in
///   its own.
///
/// ```swift
/// DragStepperField(label: "W", value: $width, range: 1...4096)
/// ```
public struct DragStepperField: View {
  private let labelContent: AnyView?
  @Binding var value: Int
  var range: ClosedRange<Int> = 1...99_999
  var step: Int = 1
  var shiftStep: Int = 10
  /// Units per two points of drag-to-scrub. Defaults to `step`; decimal fields can scrub finer
  /// than their arrow step (e.g. 0.005 MP per point while ↑/↓ step 0.05).
  var scrubStep: Int?
  var suffix: String = ""
  var showStepper: Bool = false
  /// Number of decimal places to display/edit. `0` (the default) keeps the field integer —
  /// every `Int`/`String` initializer leaves this at `0` so their rendering is unchanged. The
  /// `Double` initializers set it and scale the underlying `Int` storage by `10^decimals`, so a
  /// stored `15` renders as `1.5` at `decimals: 1` (see `formatted(_:)`).
  var decimals: Int = 0

  @Environment(\.design) var ds
  @Environment(\.inspectorScrubWriteInterval) private var scrubWriteInterval
  @State private var editText = ""
  @State private var dragStartValue: Int?
  @State private var scrubWrites = ScrubWriteCoalescer<Int>()
  /// Set by Esc so the blur that follows restores the value instead of committing the text.
  @State private var cancelsEdit = false
  @FocusState private var textFieldFocused: Bool

  public init(
    label: String,
    value: Binding<Int>,
    range: ClosedRange<Int> = 1...99_999,
    step: Int = 1,
    shiftStep: Int = 10,
    suffix: String = "",
    showStepper: Bool = false
  ) {
    if label.isEmpty {
      self.labelContent = nil
    } else {
      self.labelContent = AnyView(Text(label))
    }
    self._value = value
    self.range = range
    self.step = step
    self.shiftStep = shiftStep
    self.suffix = suffix
    self.showStepper = showStepper
  }

  public init(
    icon: String,
    value: Binding<Int>,
    range: ClosedRange<Int> = 1...99_999,
    step: Int = 1,
    shiftStep: Int = 10,
    suffix: String = "",
    showStepper: Bool = false
  ) {
    self.labelContent = AnyView(
      Image(systemName: icon)
        .font(.system(size: 9))
    )
    self._value = value
    self.range = range
    self.step = step
    self.shiftStep = shiftStep
    self.suffix = suffix
    self.showStepper = showStepper
  }

  public init<L: View>(
    value: Binding<Int>,
    range: ClosedRange<Int> = 1...99_999,
    step: Int = 1,
    shiftStep: Int = 10,
    suffix: String = "",
    showStepper: Bool = false,
    @ViewBuilder label: () -> L
  ) {
    self.labelContent = AnyView(label())
    self._value = value
    self.range = range
    self.step = step
    self.shiftStep = shiftStep
    self.suffix = suffix
    self.showStepper = showStepper
  }

  public var body: some View {
    HStack(spacing: showStepper ? ds.spacing.xxs : ds.spacing.xs) {
      if let labelContent = labelContent {
        labelView(content: labelContent)
      }
      Spacer(minLength: 0)
      valueView
      
      if showStepper {
        InspectorStepper(value: $value, in: range, step: step)
      }
    }
    .frame(minHeight: ds.spacing.inspectorFieldContentMinHeight)
    .padding(.leading, ds.spacing.inspectorFieldHorizontalPadding)
    .padding(.trailing, showStepper ? 3 : ds.spacing.inspectorFieldHorizontalPadding)
    .padding(.vertical, verticalPadding)
    .inspectorWell(classic: ds.colors.inspectorFieldBackground)
    .inspectorFocusRing(textFieldFocused)
    .contentShape(Rectangle())
    .overlay {
      if labelContent == nil && !textFieldFocused {
        Color.clear
          .contentShape(Rectangle())
          .onTapGesture { textFieldFocused = true }
          .gesture(
            DragGesture(minimumDistance: 1)
              .onChanged { scrub(by: $0.translation.width) }
              .onEnded { _ in endScrub() }
          )
      }
    }
    .onHover { hovering in
      if labelContent == nil && !textFieldFocused {
        #if os(macOS)
          if hovering {
            NSCursor.resizeLeftRight.push()
          } else {
            NSCursor.pop()
          }
        #endif
      }
    }
    // A field that goes away mid-scrub still hands its last value over.
    .onDisappear { if dragStartValue != nil { endScrub() } }
  }

  /// The field's top and bottom padding. With a stepper on the Mac, its chevrons are taller
  /// than the value, so the padding shrinks to keep the field at `inspectorControlHeight`,
  /// level with the dropdowns and segmented controls beside it (FB-1603).
  private var verticalPadding: CGFloat {
    guard showStepper, !InspectorMetrics.isTouch else {
      return ds.spacing.inspectorFieldVerticalPadding
    }
    return max(0, (ds.spacing.inspectorControlHeight - InspectorStepperMetrics.height) / 2)
  }

  // MARK: - Label (drag-to-scrub target)

  private func labelView(content: AnyView) -> some View {
    content
      .font(ds.typography.inspectorText)
      .foregroundStyle(ds.colors.inspectorFieldLabel)
      .fixedSize()
      .contentShape(Rectangle())
      .onHover { hovering in
        #if os(macOS)
          if hovering && !textFieldFocused {
            NSCursor.resizeLeftRight.push()
          } else {
            NSCursor.pop()
          }
        #endif
      }
      .gesture(
        DragGesture(minimumDistance: 1)
          .onChanged { scrub(by: $0.translation.width) }
          .onEnded { _ in endScrub() }
      )
  }

  /// Applies a drag-to-scrub translation from the drag's start value: one `scrubStep` per two
  /// points, ×5 with ⇧ and ×0.2 with ⌥ held (macOS). The field shows the new value at once;
  /// the binding gets it through `scrubWrites`, at most once per `scrubWriteInterval`.
  private func scrub(by translation: CGFloat) {
    if dragStartValue == nil {
      dragStartValue = value
      scrubWrites.begin(from: value)
    }
    guard let start = dragStartValue else { return }
    var multiplier: CGFloat = 1
    #if os(macOS)
      let flags = NSEvent.modifierFlags
      if flags.contains(.shift) { multiplier = 5 } else if flags.contains(.option) { multiplier = 0.2 }
    #endif
    let delta = Int(translation / 2 * multiplier) * (scrubStep ?? step)
    let scrubbed = min(max(start + delta, range.lowerBound), range.upperBound)
    editText = textFieldFocused ? formatted(scrubbed) : "\(formatted(scrubbed))\(suffix)"
    let binding = $value
    scrubWrites.submit(scrubbed, interval: scrubWriteInterval) { binding.wrappedValue = $0 }
  }

  /// The drag ended: the last scrubbed value is written now, if it hasn't been yet.
  private func endScrub() {
    scrubWrites.finish()
    dragStartValue = nil
  }

  // MARK: - Value (always-present text field)

  private var valueView: some View {
    TextField("", text: $editText)
      .textFieldStyle(.plain)
      .font(ds.typography.inspectorFieldValue)
      .multilineTextAlignment(.trailing)
      .foregroundStyle(ds.colors.textPrimary)
      .focused($textFieldFocused)
      .onKeyPress { press in
        let currentStep = press.modifiers.contains(.shift) ? shiftStep : step
        if press.key == .upArrow {
          value = min(max(value + currentStep, range.lowerBound), range.upperBound)
          editText = formatted(value)
          return .handled
        } else if press.key == .downArrow {
          value = min(max(value - currentStep, range.lowerBound), range.upperBound)
          editText = formatted(value)
          return .handled
        } else if press.key == .escape {
          cancelsEdit = true
          textFieldFocused = false
          return .handled
        }
        return .ignored
      }
      .onSubmit {
        commitEdit()
        textFieldFocused = false
      }
      .onChange(of: textFieldFocused) { _, focused in
        if focused {
          editText = formatted(value)
        } else if cancelsEdit {
          cancelsEdit = false
          editText = "\(formatted(value))\(suffix)"
        } else {
          commitEdit()
        }
      }
      .onChange(of: value) { _, newValue in
        // Typing only changes `editText` (value commits on submit/blur), so a `value`
        // change is always external — a label scrub, arrow key, or the parent writing
        // through the binding — and must show even while the field is focused.
        editText = textFieldFocused ? formatted(newValue) : "\(formatted(newValue))\(suffix)"
      }
      .onAppear { editText = "\(formatted(value))\(suffix)" }
      .frame(minWidth: 10)
  }

  private func commitEdit() {
    let cleanText = editText.replacingOccurrences(of: suffix, with: "").trimmingCharacters(in: .whitespacesAndNewlines)
    // `decimals == 0` keeps the original integer parse exactly; a decimal field parses the
    // typed `Double` and scales it back into the underlying `Int` storage.
    // `Double` parses "nan", "inf" and 1e300 too; clamp in `Double` space so none of them can
    // trap converting to `Int`.
    if let parsed = decimals <= 0 ? Int(cleanText).map(Double.init) : Double(cleanText),
      parsed.isFinite
    {
      let scaled = (parsed * displayDivisor).rounded()
      let clamped = Int(
        min(max(scaled, Double(range.lowerBound)), Double(range.upperBound)))
      if clamped != value {
        value = clamped
      }
    }
    editText = "\(formatted(value))\(suffix)"
  }

  /// `10^decimals` — the factor between the underlying `Int` storage and the displayed value.
  private var displayDivisor: Double { pow(10.0, Double(decimals)) }

  /// The stored `Int` rendered for display: unchanged (`"\(v)"`) for integer fields, or a
  /// fixed-decimal string (e.g. `15` → `"1.5"` at `decimals: 1`) for decimal fields.
  private func formatted(_ v: Int) -> String {
    decimals <= 0 ? "\(v)" : String(format: "%.\(decimals)f", Double(v) / displayDivisor)
  }
}

// MARK: - String Binding Convenience

extension DragStepperField {
  /// Creates a `DragStepperField` from a `Binding<String>` for compatibility
  /// with string-based binding patterns.
  public init(
    label: String,
    stringValue: Binding<String>,
    range: ClosedRange<Int> = 1...99_999,
    step: Int = 1,
    shiftStep: Int = 10,
    suffix: String = "",
    showStepper: Bool = false
  ) {
    if label.isEmpty {
      self.labelContent = nil
    } else {
      // Create a temporary ds reference by instantiating environment values,
      // but to keep it simple, just use standard font and style that matches body labelView.
      self.labelContent = AnyView(
        Text(label)
          .font(.system(size: InspectorMetrics.isTouch ? 15 : 11, weight: .regular))
      )
    }
    self.range = range
    self.step = step
    self.shiftStep = shiftStep
    self.suffix = suffix
    self.showStepper = showStepper
    self._value = Binding(
      get: { Int(stringValue.wrappedValue) ?? range.lowerBound },
      set: { stringValue.wrappedValue = String($0) }
    )
  }

  public init(
    icon: String,
    stringValue: Binding<String>,
    range: ClosedRange<Int> = 1...99_999,
    step: Int = 1,
    shiftStep: Int = 10,
    suffix: String = "",
    showStepper: Bool = false
  ) {
    self.labelContent = AnyView(
      Image(systemName: icon)
        .font(.system(size: 9))
    )
    self.range = range
    self.step = step
    self.shiftStep = shiftStep
    self.suffix = suffix
    self.showStepper = showStepper
    self._value = Binding(
      get: { Int(stringValue.wrappedValue) ?? range.lowerBound },
      set: { stringValue.wrappedValue = String($0) }
    )
  }

  public init<L: View>(
    stringValue: Binding<String>,
    range: ClosedRange<Int> = 1...99_999,
    step: Int = 1,
    shiftStep: Int = 10,
    suffix: String = "",
    showStepper: Bool = false,
    @ViewBuilder label: () -> L
  ) {
    self.labelContent = AnyView(label())
    self.range = range
    self.step = step
    self.shiftStep = shiftStep
    self.suffix = suffix
    self.showStepper = showStepper
    self._value = Binding(
      get: { Int(stringValue.wrappedValue) ?? range.lowerBound },
      set: { stringValue.wrappedValue = String($0) }
    )
  }
}

// MARK: - Double Binding Convenience

extension DragStepperField {
  /// Creates a decimal `DragStepperField` from a `Binding<Double>`. The value is scaled by
  /// `10^decimals` into the component's `Int` storage, so it displays and edits with fixed
  /// decimal places (e.g. a `1.5` line width). `range` and `step` are in the same `Double`
  /// units; `step` at `decimals` precision (e.g. `0.5`) drives the arrows and drag-scrub.
  /// `shiftStep` (⇧ arrows, default 10 × `step`) and `scrubStep` (per two points of drag,
  /// default `step`) override those separately.
  public init(
    icon: String,
    value: Binding<Double>,
    range: ClosedRange<Double>,
    step: Double = 1,
    shiftStep: Double? = nil,
    scrubStep: Double? = nil,
    decimals: Int = 1,
    suffix: String = "",
    showStepper: Bool = false
  ) {
    self.init(
      doubleValue: value, range: range, step: step, shiftStep: shiftStep, scrubStep: scrubStep,
      decimals: decimals, suffix: suffix,
      showStepper: showStepper, labelContent: AnyView(Image(systemName: icon).font(.system(size: 9))))
  }

  /// Decimal `DragStepperField` with a text label (the drag-to-scrub target). See the `icon`
  /// overload for how the `Double` value maps onto the integer storage.
  public init(
    label: String,
    value: Binding<Double>,
    range: ClosedRange<Double>,
    step: Double = 1,
    shiftStep: Double? = nil,
    scrubStep: Double? = nil,
    decimals: Int = 1,
    suffix: String = "",
    showStepper: Bool = false
  ) {
    let content: AnyView? =
      label.isEmpty ? nil : AnyView(Text(label).font(.system(size: InspectorMetrics.isTouch ? 15 : 11, weight: .regular)))
    self.init(
      doubleValue: value, range: range, step: step, shiftStep: shiftStep, scrubStep: scrubStep,
      decimals: decimals, suffix: suffix,
      showStepper: showStepper, labelContent: content)
  }

  /// Shared designated bridge for the `Double` initializers: scales the `Double` binding and
  /// its range/step into the `Int` storage by `10^decimals`.
  private init(
    doubleValue: Binding<Double>,
    range: ClosedRange<Double>,
    step: Double,
    shiftStep: Double?,
    scrubStep: Double?,
    decimals: Int,
    suffix: String,
    showStepper: Bool,
    labelContent: AnyView?
  ) {
    let clampedDecimals = max(0, decimals)
    let divisor = pow(10.0, Double(clampedDecimals))
    self.labelContent = labelContent
    self.decimals = clampedDecimals
    self.range =
      Int((range.lowerBound * divisor).rounded())...Int((range.upperBound * divisor).rounded())
    self.step = max(1, Int((step * divisor).rounded()))
    self.shiftStep = max(1, Int(((shiftStep ?? step * 10) * divisor).rounded()))
    self.scrubStep = scrubStep.map { max(1, Int(($0 * divisor).rounded())) }
    self.suffix = suffix
    self.showStepper = showStepper
    self._value = Binding(
      get: { Int((doubleValue.wrappedValue * divisor).rounded()) },
      set: { doubleValue.wrappedValue = Double($0) / divisor }
    )
  }
}

#Preview {
  struct PreviewContainer: View {
    @State private var value1 = 1552
    @State private var value2 = 100

    var body: some View {
      VStack(spacing: 8) {
        DragStepperField(label: "W", value: $value1)
        DragStepperField(value: $value2, suffix: "%") {
          Image(systemName: "percent")
        }
        DragStepperField(label: "W", value: $value1, showStepper: true)
      }
      .padding()
      .frame(width: 240)
    }
  }
  return PreviewContainer()
}
