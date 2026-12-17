import DesignSystem
import SwiftUI
import XCTest

@testable import InspectorKit

@MainActor final class GenerateButtonTests: XCTestCase {
  func testDefaultAndEmptyIconResolveToNil() {
    let textOnly = GenerateButton(label: "Generate") {}
    XCTAssertNil(textOnly.icon)
    XCTAssertNil(GenerateButton.resolvedIcon(textOnly.icon))

    let explicitNil = GenerateButton(label: "Generate", icon: nil) {}
    XCTAssertNil(explicitNil.icon)
    XCTAssertNil(GenerateButton.resolvedIcon(explicitNil.icon))

    let empty = GenerateButton(label: "Generate", icon: "") {}
    XCTAssertNil(GenerateButton.resolvedIcon(empty.icon))
  }

  func testNonEmptyIconIsPreserved() {
    let withIcon = GenerateButton(label: "Generate", icon: "sparkles") {}
    XCTAssertEqual(GenerateButton.resolvedIcon(withIcon.icon), "sparkles")
  }

  #if os(macOS)
    func testTextOnlyAndIconVariantsMeasureValidFittingSizes() {
      for style in [InspectorStyle.classic, .fluid] {
        let textOnlyHost = NSHostingView(
          rootView: GenerateButton(label: "Generate") {}
            .frame(width: 240)
            .environment(\.design, .macOS)
            .inspectorStyle(style)
        )
        let withIconHost = NSHostingView(
          rootView: GenerateButton(label: "Generate", icon: "sparkles") {}
            .frame(width: 240)
            .environment(\.design, .macOS)
            .inspectorStyle(style)
        )

        XCTAssertGreaterThan(textOnlyHost.fittingSize.height, 0)
        XCTAssertGreaterThan(withIconHost.fittingSize.height, 0)
      }
    }
  #endif
}
