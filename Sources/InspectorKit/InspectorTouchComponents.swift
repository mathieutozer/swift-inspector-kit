import DesignSystem
import SwiftUI

// The iPad inspector's components: a section is a white card of 44 pt rows, labels on the
// left in the secondary color, values on the right; numbers are pills, stepped values − / +
// steppers, choices menu rows, colors a well with hex and opacity pills. Inspectors use them on
// touch (`InspectorMetrics.isTouch`) in place of the Mac's dense rows.

// MARK: - Tokens

extension DesignColors {
  /// The fill of a touch pill, stepper or icon button: iOS's tertiary fill (#7676801F).
  public var inspectorTouchFill: Color {
    #if os(iOS)
    Color(uiColor: .tertiarySystemFill)
    #else
    Color.gray.opacity(0.12)
    #endif
  }
}

/// The touch inspector's fixed metrics (board c7vYf).
public enum InspectorTouchMetrics {
  /// A row's height.
  public static let rowHeight: CGFloat = 44
  /// A pill's, stepper's or icon button's height.
  public static let controlHeight: CGFloat = 36
  /// A pill's corner radius.
  public static let controlRadius: CGFloat = 10
  /// A card's corner radius.
  public static let cardRadius: CGFloat = 16
  /// A row's leading inset, where its label starts.
  public static let rowLeading: CGFloat = 14
  /// A row's trailing inset.
  public static let rowTrailing: CGFloat = 12
  /// The gap between sections.
  public static let sectionSpacing: CGFloat = 8
}

// MARK: - Card and section

/// A section's card: white on the column's grouped background, its rows separated by
/// `InspectorCardDivider`s.
public struct InspectorCard<Content: View>: View {
  private let content: Content
  @Environment(\.design) private var ds

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      content
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(
      ds.colors.inspectorCardBackground,
      in: RoundedRectangle(cornerRadius: InspectorTouchMetrics.cardRadius, style: .continuous))
  }
}

/// The hairline between two rows of a card, inset to the labels.
public struct InspectorCardDivider: View {
  public init() {}

  public var body: some View {
    Divider().padding(.leading, InspectorTouchMetrics.rowLeading)
  }
}

/// A section's title above its card ("GEOMETRY"), with an optional trailing control such as
/// `InspectorTouchAddButton`.
public struct InspectorTouchSectionHeader<Trailing: View>: View {
  private let title: String
  private let trailing: Trailing
  @Environment(\.design) private var ds

  public init(_ title: String, @ViewBuilder trailing: () -> Trailing) {
    self.title = title
    self.trailing = trailing()
  }

  public var body: some View {
    HStack(spacing: 8) {
      Text(title.uppercased())
        .font(.system(size: 13, weight: .semibold))
        .foregroundStyle(ds.colors.textSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
      trailing
    }
    .frame(minHeight: 32)
    .padding(.leading, InspectorTouchMetrics.rowLeading)
    .padding(.trailing, 4)
    .padding(.top, 8)
  }
}

extension InspectorTouchSectionHeader where Trailing == EmptyView {
  public init(_ title: String) {
    self.init(title) { EmptyView() }
  }
}

/// A section header's +: a 30 pt tinted circle.
public struct InspectorTouchAddButton: View {
  private let action: () -> Void
  @Environment(\.design) private var ds

  public init(action: @escaping () -> Void) {
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: "plus")
        .font(.system(size: 13, weight: .bold))
        .foregroundStyle(ds.colors.accent)
        .frame(width: 30, height: 30)
        .background(ds.colors.accent.opacity(0.15), in: Circle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel("Add")
  }
}

// MARK: - Rows

/// A card row: at least 44 pt, inset to the labels.
public struct InspectorTouchRow<Content: View>: View {
  private let content: Content

  public init(@ViewBuilder content: () -> Content) {
    self.content = content()
  }

  public var body: some View {
    HStack(spacing: 10) {
      content
    }
    .frame(minHeight: InspectorTouchMetrics.rowHeight)
    .padding(.leading, InspectorTouchMetrics.rowLeading)
    .padding(.trailing, InspectorTouchMetrics.rowTrailing)
  }
}

/// A row's label: 15 pt, secondary.
public struct InspectorTouchLabel: View {
  private let text: String
  private let width: CGFloat?
  @Environment(\.design) private var ds

  public init(_ text: String, width: CGFloat? = nil) {
    self.text = text
    self.width = width
  }

  public var body: some View {
    Text(text)
      .font(.system(size: 15))
      .foregroundStyle(ds.colors.textSecondary)
      .lineLimit(1)
      .frame(width: width, alignment: .leading)
  }
}

/// A choice as a row: the label, then the chosen option and ⌃⌄, opening a native menu.
public struct InspectorMenuRow: View {
  private let label: String
  @Binding private var selection: String
  private let options: [String]
  @Environment(\.design) private var ds

  /// - Parameters:
  ///   - selection: the chosen option, one of `options`.
  public init(_ label: String, selection: Binding<String>, options: [String]) {
    self.label = label
    self._selection = selection
    self.options = options
  }

  public var body: some View {
    Menu {
      Picker(label, selection: $selection) {
        ForEach(options, id: \.self) { Text($0).tag($0) }
      }
    } label: {
      InspectorTouchRow {
        InspectorTouchLabel(label, width: 86)
        // Nothing chosen yet (a new panel's shot): a placeholder rather than a blank row.
        let isChosen = options.contains(selection)
        Text(isChosen ? selection : "Choose")
          .font(.system(size: 15))
          .foregroundStyle(isChosen ? ds.colors.textPrimary : ds.colors.textTertiary)
          .lineLimit(1)
          .frame(maxWidth: .infinity, alignment: .trailing)
        Image(systemName: "chevron.up.chevron.down")
          .font(.system(size: 12, weight: .semibold))
          .foregroundStyle(ds.colors.textTertiary)
      }
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }
}

/// An on/off setting as a row: the label, then a switch.
public struct InspectorSwitchRow: View {
  private let label: String
  @Binding private var isOn: Bool
  @Environment(\.design) private var ds

  public init(_ label: String, isOn: Binding<Bool>) {
    self.label = label
    self._isOn = isOn
  }

  public var body: some View {
    InspectorTouchRow {
      Toggle(isOn: $isOn) {
        Text(label)
          .font(.system(size: 15))
          .foregroundStyle(ds.colors.textPrimary)
      }
      .toggleStyle(.switch)
    }
  }
}

/// A value moved in steps as a row: the label, then a − / + stepper.
public struct InspectorStepperRow: View {
  private let label: String
  @Binding private var value: Double
  private let range: ClosedRange<Double>
  private let step: Double
  private let format: String

  public init(
    _ label: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double = 1,
    format: String = "%.0f"
  ) {
    self.label = label
    self._value = value
    self.range = range
    self.step = step
    self.format = format
  }

  public var body: some View {
    InspectorTouchRow {
      InspectorTouchLabel(label)
        .frame(maxWidth: .infinity, alignment: .leading)
      InspectorStepperPill(value: $value, range: range, step: step, format: format)
        .frame(width: 140)
    }
  }
}

// MARK: - Controls

/// A number as a pill: a short label ("W") and the value, which scrubs when dragged sideways
/// and takes the number pad when tapped. A scrub writes the binding at most once per frame
/// (`inspectorScrubWriteInterval`), and its last value when the drag ends.
public struct InspectorNumberPill: View {
  private let label: String
  private let symbol: String?
  @Binding private var value: Double
  private let range: ClosedRange<Double>
  private let step: Double
  private let format: String
  private let suffix: String
  @State private var text = ""
  @State private var dragStart: Double?
  @State private var scrubWrites = ScrubWriteCoalescer<Double>()
  @FocusState private var isFocused: Bool
  @Environment(\.design) private var ds
  @Environment(\.inspectorScrubWriteInterval) private var scrubWriteInterval

  public init(
    _ label: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double = 1,
    format: String = "%.0f", suffix: String = "", symbol: String? = nil
  ) {
    self.label = label
    self.symbol = symbol
    self._value = value
    self.range = range
    self.step = step
    self.format = format
    self.suffix = suffix
  }

  public var body: some View {
    HStack(spacing: 6) {
      if let symbol {
        Image(systemName: symbol)
          .font(.system(size: 13, weight: .medium))
          .foregroundStyle(ds.colors.textTertiary)
      }
      if !label.isEmpty {
        Text(label)
          .font(.system(size: 13, weight: .medium))
          .foregroundStyle(ds.colors.textTertiary)
      }
      TextField("", text: $text)
        .font(.system(size: 15, weight: .medium, design: .monospaced))
        .foregroundStyle(ds.colors.textPrimary)
        .multilineTextAlignment(.trailing)
        .focused($isFocused)
        #if os(iOS)
        .keyboardType(.decimalPad)
        #endif
        .onSubmit(commit)
        .onChange(of: isFocused) { _, focused in if !focused { commit() } }
    }
    .padding(.horizontal, 12)
    .frame(height: InspectorTouchMetrics.controlHeight)
    .background(
      ds.colors.inspectorTouchFill,
      in: RoundedRectangle(cornerRadius: InspectorTouchMetrics.controlRadius, style: .continuous))
    .contentShape(Rectangle())
    // Dragging sideways scrubs, a step per 4 pt; a tap still reaches the field.
    .simultaneousGesture(
      DragGesture(minimumDistance: 8)
        .onChanged { drag in
          guard !isFocused else { return }
          let start = dragStart ?? value
          if dragStart == nil { scrubWrites.begin(from: start) }
          dragStart = start
          let steps = (drag.translation.width / 4).rounded()
          let scrubbed = min(max(start + steps * step, range.lowerBound), range.upperBound)
          text = display(scrubbed)
          let binding = $value
          scrubWrites.submit(scrubbed, interval: scrubWriteInterval) { binding.wrappedValue = $0 }
        }
        .onEnded { _ in endScrub() })
    .onAppear { text = display(value) }
    .onDisappear { if dragStart != nil { endScrub() } }
    .onChange(of: value) { _, newValue in if !isFocused { text = display(newValue) } }
  }

  /// The drag ended: the last scrubbed value is written now, if it hasn't been yet.
  private func endScrub() {
    scrubWrites.finish()
    dragStart = nil
  }

  private func display(_ value: Double) -> String {
    String(format: format, value) + suffix
  }

  private func commit() {
    let digits = text.replacingOccurrences(of: suffix, with: "")
      .trimmingCharacters(in: .whitespaces)
    if let parsed = Double(digits) {
      value = min(max(parsed, range.lowerBound), range.upperBound)
    }
    text = display(value)
  }
}

/// A value moved in steps: − value +.
public struct InspectorStepperPill: View {
  @Binding private var value: Double
  private let range: ClosedRange<Double>
  private let step: Double
  private let format: String
  @Environment(\.design) private var ds

  public init(
    value: Binding<Double>, range: ClosedRange<Double>, step: Double = 1, format: String = "%.0f"
  ) {
    self._value = value
    self.range = range
    self.step = step
    self.format = format
  }

  public var body: some View {
    HStack(spacing: 4) {
      stepButton("minus", by: -step)
        .disabled(value <= range.lowerBound)
      Text(String(format: format, value))
        .font(.system(size: 15, weight: .medium, design: .monospaced))
        .foregroundStyle(ds.colors.textPrimary)
        .frame(maxWidth: .infinity)
      stepButton("plus", by: step)
        .disabled(value >= range.upperBound)
    }
    .padding(.horizontal, 4)
    .frame(height: InspectorTouchMetrics.controlHeight)
    .background(
      ds.colors.inspectorTouchFill,
      in: RoundedRectangle(cornerRadius: InspectorTouchMetrics.controlRadius, style: .continuous))
  }

  private func stepButton(_ symbol: String, by delta: Double) -> some View {
    Button {
      value = min(max(value + delta, range.lowerBound), range.upperBound)
    } label: {
      Image(systemName: symbol)
        .font(.system(size: 14, weight: .semibold))
        .foregroundStyle(ds.colors.textPrimary)
        .frame(width: 32, height: 32)
        .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(delta < 0 ? "Decrease" : "Increase")
  }
}

/// A 36 pt square icon button on the touch fill.
public struct InspectorTouchIconButton: View {
  private let symbol: String
  private let label: String
  private let action: () -> Void
  @Environment(\.design) private var ds

  public init(_ symbol: String, label: String, action: @escaping () -> Void) {
    self.symbol = symbol
    self.label = label
    self.action = action
  }

  public var body: some View {
    Button(action: action) {
      Image(systemName: symbol)
        .font(.system(size: 15, weight: .medium))
        .foregroundStyle(ds.colors.textPrimary)
        .frame(width: InspectorTouchMetrics.controlHeight, height: InspectorTouchMetrics.controlHeight)
        .background(
          ds.colors.inspectorTouchFill,
          in: RoundedRectangle(
            cornerRadius: InspectorTouchMetrics.controlRadius, style: .continuous))
    }
    .buttonStyle(.plain)
    .accessibilityLabel(label)
  }
}

/// A color as a row: the label, a well that opens the system color picker, the hex value and
/// the opacity, both editable.
public struct InspectorColorRow: View {
  private let label: String
  @Binding private var color: Color
  @Binding private var opacity: Int
  @State private var hex = ""
  @FocusState private var hexFocused: Bool
  @Environment(\.design) private var ds

  /// - Parameters:
  ///   - color: the color without its alpha.
  ///   - opacity: its alpha, 0 to 100.
  public init(_ label: String, color: Binding<Color>, opacity: Binding<Int>) {
    self.label = label
    self._color = color
    self._opacity = opacity
  }

  public var body: some View {
    HStack(spacing: 8) {
      InspectorTouchLabel(label, width: 52)
      // A plain well, as the board draws it; the system picker sits over it, all but invisible,
      // and opens on a tap.
      Circle()
        .fill(color)
        .overlay(Circle().strokeBorder(ds.colors.border, lineWidth: 1))
        .frame(width: 30, height: 30)
        .overlay {
          ColorPicker(label, selection: $color, supportsOpacity: false)
            .labelsHidden()
            .opacity(0.02)
        }
      HStack(spacing: 4) {
        Text("#")
          .font(.system(size: 13))
          .foregroundStyle(ds.colors.textTertiary)
        TextField("", text: $hex)
          .font(.system(size: 15, design: .monospaced))
          .foregroundStyle(ds.colors.textPrimary)
          .focused($hexFocused)
          #if os(iOS)
          .textInputAutocapitalization(.characters)
          #endif
          .autocorrectionDisabled()
          .onSubmit(commitHex)
          .onChange(of: hexFocused) { _, focused in if !focused { commitHex() } }
      }
      .padding(.horizontal, 10)
      .frame(maxWidth: .infinity, minHeight: InspectorTouchMetrics.controlHeight)
      .background(
        ds.colors.inspectorTouchFill,
        in: RoundedRectangle(cornerRadius: InspectorTouchMetrics.controlRadius, style: .continuous))
      HStack(spacing: 4) {
        Image(systemName: "circle.lefthalf.filled")
          .font(.system(size: 13, weight: .medium))
          .foregroundStyle(ds.colors.textTertiary)
        InspectorNumberPillField(value: $opacity, range: 0...100, suffix: "%")
      }
      .padding(.horizontal, 10)
      .frame(width: 84, height: InspectorTouchMetrics.controlHeight)
      .background(
        ds.colors.inspectorTouchFill,
        in: RoundedRectangle(cornerRadius: InspectorTouchMetrics.controlRadius, style: .continuous))
    }
    .frame(minHeight: 52)
    .padding(.leading, InspectorTouchMetrics.rowLeading)
    .padding(.trailing, 10)
    .onAppear { hex = hexFromColor(color) }
    .onChange(of: color) { _, newColor in if !hexFocused { hex = hexFromColor(newColor) } }
  }

  private func commitHex() {
    let parsed = colorFromHex(hex.trimmingCharacters(in: .whitespaces))
    if parsed != .clear { color = parsed }
    hex = hexFromColor(color)
  }
}

/// A bare integer field for inside a pill (the color row's opacity).
struct InspectorNumberPillField: View {
  @Binding var value: Int
  let range: ClosedRange<Int>
  let suffix: String
  @State private var text = ""
  @FocusState private var isFocused: Bool
  @Environment(\.design) private var ds

  var body: some View {
    TextField("", text: $text)
      .font(.system(size: 15, design: .monospaced))
      .foregroundStyle(ds.colors.textPrimary)
      .focused($isFocused)
      #if os(iOS)
      .keyboardType(.numberPad)
      #endif
      .onSubmit(commit)
      .onChange(of: isFocused) { _, focused in if !focused { commit() } }
      .onAppear { text = "\(value)\(suffix)" }
      .onChange(of: value) { _, newValue in if !isFocused { text = "\(newValue)\(suffix)" } }
  }

  private func commit() {
    if let parsed = Int(text.replacingOccurrences(of: suffix, with: "")) {
      value = min(max(parsed, range.lowerBound), range.upperBound)
    }
    text = "\(value)\(suffix)"
  }
}

/// The card that ends a node's inspector: Locked, then a quiet Delete.
public struct InspectorFooterCard: View {
  @Binding private var isLocked: Bool
  private let onDelete: () -> Void
  @Environment(\.design) private var ds

  public init(isLocked: Binding<Bool>, onDelete: @escaping () -> Void) {
    self._isLocked = isLocked
    self.onDelete = onDelete
  }

  public var body: some View {
    HStack(spacing: 10) {
      Toggle(isOn: $isLocked) {
        Text("Locked")
          .font(.system(size: 15))
          .foregroundStyle(ds.colors.textPrimary)
      }
      .toggleStyle(.switch)
      Button(action: onDelete) {
        Image(systemName: "trash")
          .font(.system(size: 16, weight: .medium))
          .foregroundStyle(ds.colors.textSecondary)
          .frame(width: 44, height: 44)
          .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Delete")
    }
    .frame(minHeight: 52)
    .padding(.leading, InspectorTouchMetrics.rowLeading)
    .padding(.trailing, 4)
    .background(
      ds.colors.inspectorCardBackground,
      in: RoundedRectangle(cornerRadius: InspectorTouchMetrics.cardRadius, style: .continuous))
  }
}
