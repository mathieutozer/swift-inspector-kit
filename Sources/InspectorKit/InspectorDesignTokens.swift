import DesignSystem
import SwiftUI

// MARK: - Touch metrics

/// Whether the inspector is laid out for touch: on iPadOS (and iOS) every inspector uses the
/// touch metrics of the "InspectorKit — iPad" board — 44 pt rows, 36 pt fields, 15 pt labels and
/// values, sections as cards with their titles above them. The Mac keeps its dense metrics.
public enum InspectorMetrics {
  /// `true` on iOS and iPadOS.
  public static var isTouch: Bool {
    #if os(iOS) || os(visionOS)
    true
    #else
    false
    #endif
  }
}

// MARK: - Inspector Field Tokens

extension DesignColors {
  /// Background fill for inspector pill fields (drag stepper, dimension fields).
  public var inspectorFieldBackground: Color {
    DesignColors.adaptiveColor(
      light: Color(white: 0.94), // Sleek light gray fill
      dark: Color(white: 0.18)   // Sleek dark gray fill
    )
  }

  /// Border color for inspector pill fields.
  public var inspectorFieldBorder: Color { border }

  /// Label color for short-form labels (W, H, X, Y) inside pill fields.
  public var inspectorFieldLabel: Color { textTertiary }

  /// The card behind a section's controls on touch (an inset-grouped list's cell).
  public var inspectorCardBackground: Color { surface }
}

extension DesignTypography {
  /// Numeric value font inside inspector pill fields (drag stepper, dimension fields):
  /// monospaced so scrubbed values don't jitter, per the Sketch `DragStepperField` master.
  /// 15 pt on touch.
  public var inspectorFieldValue: Font {
    .system(size: InspectorMetrics.isTouch ? 15 : 12, weight: .semibold, design: .monospaced)
  }

  /// An inspector's labels and values: the Mac's caption, 15 pt on touch.
  public var inspectorText: Font {
    InspectorMetrics.isTouch ? .system(size: 15) : caption
  }

  /// A section's title: the Mac's caption inside the section; on touch 13 pt, above the card,
  /// as an inset-grouped list's header.
  public var inspectorSectionTitle: Font {
    InspectorMetrics.isTouch ? .system(size: 13) : caption
  }

  /// A small fixed-size font (a field's W/H label, a dropdown's chevron) at `macSize` on the
  /// Mac, and at a touch size on iOS.
  public func inspectorSmall(_ macSize: CGFloat, weight: Font.Weight = .regular) -> Font {
    .system(size: InspectorMetrics.isTouch ? max(macSize + 3, 13) : macSize, weight: weight)
  }
}

extension DesignSpacing {
  /// Compact vertical padding for inspector inputs (matches Figma/Sketch reference heights).
  public var inspectorFieldVerticalPadding: CGFloat { 3.0 }

  /// Compact horizontal padding for inspector inputs; roomier on touch.
  public var inspectorFieldHorizontalPadding: CGFloat { InspectorMetrics.isTouch ? 12 : 8.0 }

  /// Minimum content height inside inspector pill fields. With the 3pt vertical padding
  /// this pins every pill to the 22pt height of the Sketch masters, so dropdowns and
  /// steppers align when placed side by side. On touch the pills are 36 pt.
  public var inspectorFieldContentMinHeight: CGFloat { InspectorMetrics.isTouch ? 30 : 16.0 }

  /// The height of a segmented control, a picker pill or an icon button: 22 pt on the Mac,
  /// 36 pt on touch.
  public var inspectorControlHeight: CGFloat { InspectorMetrics.isTouch ? 36 : 22 }

  /// A row's minimum height: none on the Mac, the 44 pt touch target on touch.
  public var inspectorRowMinHeight: CGFloat { InspectorMetrics.isTouch ? 44 : 0 }

  /// A color well's diameter: 16 pt on the Mac, 28 pt on touch.
  public var inspectorWellSize: CGFloat { InspectorMetrics.isTouch ? 28 : 16 }

  /// The padding inside a section's card on touch.
  public var inspectorCardPadding: CGFloat { 12 }
}

extension DesignRadius {
  /// Rounded corners for inspector fields matching reference screenshots; 10 pt on touch.
  public var inspectorFieldCornerRadius: CGFloat { InspectorMetrics.isTouch ? 10 : 6.0 }

  /// Corner radius of a section's card on touch.
  public var inspectorCardCornerRadius: CGFloat { 12 }

  /// Corner radius of floating inspector popover cards (fill editor, color panel).
  public var inspectorPopoverCornerRadius: CGFloat { 16.0 }

  /// Corner radius of the image well inside fill-editor popovers.
  public var inspectorImageWellCornerRadius: CGFloat { 10.0 }

  /// Corner radius of the fill-mode picker pill (its selected segment uses this minus
  /// the 2pt inner padding, so the curves stay concentric).
  public var inspectorModePickerCornerRadius: CGFloat { 8.0 }

  /// Corner radius of image thumbnails in fill-editor strips.
  public var inspectorThumbnailCornerRadius: CGFloat { 8.0 }
}
