#if os(macOS)
  import AppKit
  import DesignSystem
  import SwiftUI
  import XCTest

  @testable import InspectorKit

  /// Every one-line control in a Mac inspector row is the same height, so a column of mixed
  /// controls (a segmented picker, a dropdown, a picker pill, a stepper field) lines up
  /// (FB-1603: segmented pickers drew shorter than the dropdowns, steppers taller).
  @MainActor final class InspectorRowHeightTests: XCTestCase {
    private var expected: CGFloat { DesignSystem.macOS.spacing.inspectorControlHeight }

    private func height(_ view: some View, style: InspectorStyle) -> CGFloat {
      let host = NSHostingView(
        rootView: view.frame(width: 240).environment(\.design, .macOS).inspectorStyle(style))
      return host.fittingSize.height
    }

    private func assertRowHeight(
      _ view: some View, _ name: String, file: StaticString = #filePath, line: UInt = #line
    ) {
      for style in [InspectorStyle.classic, .fluid] {
        XCTAssertEqual(
          height(view, style: style), expected, accuracy: 0.5, "\(name), \(style)",
          file: file, line: line)
      }
    }

    func testSegmentControlIsControlHeight() {
      assertRowHeight(
        InspectorSegmentControl(selection: .constant("Horizontal"), options: ["Horizontal", "Vertical"]) {
          Text($0).font(.system(size: 10, weight: .medium))
        },
        "InspectorSegmentControl")
    }

    func testIconSegmentControlIsControlHeight() {
      assertRowHeight(
        InspectorSegmentControl(selection: .constant("a"), options: ["a", "b", "c"]) { _ in
          Image(systemName: "text.aligncenter").font(.system(size: 11, weight: .medium))
        },
        "InspectorSegmentControl (icons)")
    }

    func testDropdownIsControlHeight() {
      assertRowHeight(
        InspectorDropdown(selection: .constant("Oval"), options: ["Oval", "Box"]),
        "InspectorDropdown")
    }

    func testStepperFieldIsControlHeight() {
      assertRowHeight(
        DragStepperField(label: "W", value: .constant(15), range: 0...100), "DragStepperField")
    }

    func testStepperFieldWithStepperIsControlHeight() {
      assertRowHeight(
        DragStepperField(label: "W", value: .constant(15), range: 0...100, showStepper: true),
        "DragStepperField (stepper)")
    }
  }
#endif
