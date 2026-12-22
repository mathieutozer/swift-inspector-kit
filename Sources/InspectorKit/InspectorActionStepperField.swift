import SwiftUI

/// An integer stepper whose scrub handle also performs an action on click.
public struct InspectorActionStepperField: View {
  private let icon: String
  private let title: String
  private let actionIdentifier: String?
  private let action: () -> Void
  private let value: Binding<Int>
  private let range: ClosedRange<Int>
  @Namespace private var field
  @State private var handle = CGRect.zero

  public init(
    _ title: String, icon: String, value: Binding<Int>, range: ClosedRange<Int>,
    actionIdentifier: String? = nil, action: @escaping () -> Void
  ) {
    self.title = title
    self.icon = icon
    self.value = value
    self.range = range
    self.actionIdentifier = actionIdentifier
    self.action = action
  }

  public var body: some View {
    DragStepperField(value: value, range: range, showStepper: true) {
      Image(systemName: icon)
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(.secondary)
        .frame(width: 18, height: 16)
        .contentShape(.rect)
        .onGeometryChange(for: CGRect.self) { [field] in
          $0.frame(in: .named(field))
        } action: {
          handle = $0
        }
        .accessibilityRepresentation {
          if let actionIdentifier {
            Button(title, action: action).accessibilityIdentifier(actionIdentifier)
          } else {
            Button(title, action: action)
          }
        }
        .help(title)
    }
    .coordinateSpace(name: field)
    // Observe from outside the stepper. A gesture on the label itself can
    // steal small drags from the stepper or trigger a click after a scrub.
    .simultaneousGesture(
      DragGesture(minimumDistance: 1).exclusively(before: SpatialTapGesture())
        .onEnded { result in
          if case .second(let tap) = result, handle.contains(tap.location) { action() }
        }
    )
  }
}
