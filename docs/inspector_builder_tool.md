# Inspector Builder: Interactive Design Tool

The **Inspector Builder** is a visual design tool built directly into the example app. It allows designers and developers to rapidly prototype custom inspector panel layouts using **InspectorKit**'s own components. It features a drag-and-drop workspace, template presets, automatic disk persistence, and a configuration sidebar built out of the component library itself.

---

## 🎨 Visual Alignment & Styling Patterns

To stay pixel-consistent with production inspectors built from InspectorKit, the tool implements the exact AppKit/UIKit design parameters:

### 1. Flush Inspector Panel Layout
* Rather than rendering a floating, rounded card, the simulated inspector preview on the canvas is formatted exactly like a production macOS sidebar panel:
  * **Width:** Resizable from `200pt` to `600pt` (default `320pt`).
  * **Margins & Padding:** Flush `14pt` padding on all sides.
  * **Color Palette:** Filled with standard `Color(NSColor.windowBackgroundColor)` matching native macOS window frames.
  * **Borders:** Thin `0.5` opacity borders outlining the panel.
* This ensures that when testing components side-by-side, the alignment, sizing, and text wrapping are identical to their actual app execution.

### 2. Zero-Deformation Floating Overlays
* To prevent layout elements (like reorder grips or delete icons) from squishing or altering the width of components under test:
  * Grip/trash controls are rendered as a floating `HStack` inside a `ZStack` aligned to the top-right corner.
  * Selection outlines are drawn as overlays (`RoundedRectangle.strokeBorder`) with `allowsHitTesting(false)`.
  * The components themselves stretch to 100% of the panel's interior width with zero deformation, keeping text and scrubber fields at production pixel positions.

### 3. Dynamic Section Grouping & Spacing
* Real inspectors group elements inside `InspectorGroup` cards separated by `14pt` margins, while internal rows are separated by `8pt`.
* The canvas simulates this grouping dynamically:
  * A `VStack` with default `8pt` spacing wraps the canvas elements (matching the `InspectorGroup` row spacing).
  * Whenever a component is a primary header (`.section`), it receives a top-margin padding of `14pt`.
  * Whenever a component is a secondary subheader (`.subsection`), it receives a top-margin padding of `10pt`.
  * This automatically organizes the linear component list into visual blocks that match the real inspector group boundaries.

### 4. Inspector Primitives for Editing & Presets
* The right-hand configuration sidebar (**the inspector for the inspector**) follows the exact same patterns:
  * Headers are defined using `InspectorSection`.
  * Input fields and labels are wrapped in `InspectorGroup` for consistent spacing.
  * Action buttons (such as preset selectors and delete buttons) are built using `InspectorButton` (from `InspectorKit`) to guarantee consistent interactive states, fonts, and hover colors.

---

## 👁 Hide Editor Chrome / Live Preview Toggle

A **Hide Editor Chrome / Show Editor Chrome** button is located in the canvas toolbar. When active:
* **Library Hidden:** The left-hand library template panel is hidden, letting the dotted workspace expand.
* **Outlines & Grips Removed:** All component highlight borders, drag grips, and hover trash icons are completely removed.
* **Gestures Safeguarded:** Drag-to-reorder, click-to-select, and drop-to-insert actions are completely disabled, preventing accidental layout modifications.
* **Uncompressed Live View:** The panel functions as a clean, production-grade inspector readout, allowing developers to test scrubber fields and text entries exactly as they would behave in a finalized release.

---

## ⛓ Horizontal Stacking (Inspector Row Container)

Designers can stack controls horizontally to prototype compact rows (e.g., side-by-side fields, sliders, or icon buttons):
* **Drop Target:** You can drag and drop fields (text inputs, dropdowns, steppers, buttons, etc.) from the library directly onto an `Inspector Row` container in the canvas.
* **Smart Insertion:** Selecting an `Inspector Row` in the canvas and clicking any "+" button in the Library automatically inserts that item as a child in the row.
* **Native Integration:** Stacks elements inside a native `InspectorRow` view builder layout. Redundant outer titles are excluded to preserve layout space.
* **Auto-Flow Layout:** Items stacked in a row automatically expand equally (`.frame(maxWidth: .infinity)`) to fill the container's width. Label readouts are hidden for child fields to match standard horizontal inline patterns.
* **Nested Reordering:** Child components can be dragged and reordered horizontally *within* the row, or deleted individually via floating controls.
* **Deep Editing:** Clicking a nested child component directly opens its settings in the sidebar for configuration.

---

## 🧼 Flat Component Hierarchy (No Double-Card Backgrounds)

To ensure the canvas remains perfectly faithful to actual inspector designs:
* **Transparent Container Rows:** The `.row` components and the nested child item containers (`MiniCanvasRowContainer`) are entirely transparent (`Color.clear` background, `0` corner radius).
* **No Background Double-Wrapping:** The helper white cards and grey boxes around stack rows have been removed completely under all modes (both edit and live preview). 
* **Outline Selection Indicators:** Grid alignment, focus bounds, and drag boundaries are illustrated cleanly using hollow stroke outlines (`RoundedRectangle.strokeBorder`) that overlay the canvas only when editing, avoiding structural layout deformations.

---

## ⚙️ Custom API Options Configuration

Every component exposes its underlying SwiftUI code parameters in the configuration panel:
* **SF Symbol Icons:** Specify custom SF Symbol names for `.textField`, `.dropdown`, `.stepper`, and `.subsection` trailing actions to render icons instead of text labels.
* **Scrub-Only Steppers:** Toggling "Show Stepper Arrows" off on a `.stepper` replaces the dual control with a clean, space-saving drag-to-scrub text field (matching custom narrow-pane macOS controls).
* **Slider Formats:** Custom numeric format strings (e.g., `%.2f` or `%.0f`) can be inputted to format slider value readouts on the fly.
* **Bound Limits:** Control min/max ranges and step sizes directly from the sidebar.

---

## 📦 Comprehensive Component Library

Every single component in the **InspectorKit** framework is surfaced and available for canvas design:

| Component Type | Enum Case | Default Attributes / Purpose |
| :--- | :--- | :--- |
| **Section Header** | `.section` | Primary group label with optional sublabel description |
| **Subsection Header** | `.subsection` | Indented subheading with customizable SF Symbol trailing action button |
| **Label + Value Row** | `.labelValue` | Display a static title and aligned value text |
| **Text Field Row** | `.textField` | Pill text input with placeholder, default value, and custom leading icon |
| **Slider Row** | `.slider` | Double value slider supporting customizable decimal formats and min/max |
| **Int Slider Row** | `.intSlider` | Integer value slider showing active integer progress readout |
| **Stepper Row** | `.stepper` | Dual drag-to-scrub field + arrows. Supports icon overrides and scrub-only toggles |
| **Dropdown Row** | `.dropdown` | Choice menu selector with leading icon and customizable CSV options list |
| **Color Fill Row** | `.colorFill` | Color swatch row displaying hex values and active opacity steppers |
| **Blend Mode & Opacity** | `.blendModeOpacity` | Combined dropdown selection and opacity stepper row |
| **Generate Button** | `.generateButton` | Reusable bottom-fill generation action button containing standard sparks icon |
| **Inspector Row** | `.row` | Horizontal container row allowing side-by-side component stacks |
| **Transform Fields** | `.transformFields` | Layout pane displaying X, Y coordinates, rotation degree, and horizontal/vertical flips |
| **Dimension Fields** | `.dimensionFields` | Dual width/height inputs with aspect ratio lock and resize-to-fit trigger buttons |
| **Corner Fields** | `.cornerFields` | Sync/async corner shape dropdown selection (Rounded, Cut, Squircle) & radius stepper |
| **Gauge Row** | `.gaugeRow` | Accessory circular progress gauge with drag-sweep capacity filled value readout |
| **Segment Control** | `.segmentControl` | Segmented tab button selection row created from customizable options |
| **Toggle Chip Row** | `.toggleChip` | Horizontal list of toggleable capsules matching facet/filter layouts |
| **Tag Input Row** | `.tagInput` | Horizontal scrollable chip set with a free-text input field adding tags on enter |
| **Layer Style Row** | `.layerStyle` | Preset row displaying layer style names and trailing swap button triggers |
| **Inspector Button** | `.button` | Standard macOS style option buttons supporting leading icons and prominent styles |

---

## 🛡 Crash-Proof Binding Architecture

To prevent index out-of-range exceptions during canvas and row item deletions:
* **Plain Value Lists:** ForEach loops (`ForEach(state.items)` and `ForEach(children)`) iterate over plain value types instead of indexing binding structures directly.
* **Dynamic UUID Binding Resolver:** Row containers (`CanvasRowContainer` and `MiniCanvasRowContainer`) resolve their bindings dynamically by searching for the target UUID in the model array. If the item is deleted, the finder returns `nil` and the container safely outputs `EmptyView()` during transition frames, avoiding out-of-bounds subscripts.

---

## 🏗 Architecture & Code Structure

The design tool consists of the following types and views defined in [InspectorBuilderView.swift](../Example/Sources/InspectorBuilderView.swift):

```mermaid
graph TD
    RootView -->|selection == .inspectorBuilder| ContentCanvas
    RootView -->|selection == .inspectorBuilder| SidebarController
    
    ContentCanvas --> InspectorBuilderCanvasView
    SidebarController --> InspectorBuilderSidebarView
    
    InspectorBuilderCanvasView --> LibraryView
    InspectorBuilderCanvasView --> DottedCanvas[Dotted Workspace Canvas]
    DottedCanvas --> ScrollPreview[Virtual Inspector ScrollView]
    ScrollPreview --> CanvasRowContainer
    
    CanvasRowContainer --> LiveComponentPreview
    LiveComponentPreview --> ComponentView[Rendered InspectorKit Component]
    LiveComponentPreview -->|Type == .row| HStackRow[HStack Container]
    HStackRow --> MiniCanvasRowContainer
    MiniCanvasRowContainer --> MiniComponentPreview
    
    InspectorBuilderSidebarView -->|Item Selected| ComponentSpecificConfigView
    InspectorBuilderSidebarView -->|No Item Selected| PresetsPanel[Presets & Canvas Settings]
    
    InspectorBuilderState[(InspectorBuilderState)]
    InspectorBuilderState -.->|Auto-save / Load| JSONFile[(inspector_builder_designs.json)]
```

### Key Components:

1. **`InspectorBuilderItem`**: Codable struct representing a single inspector component in the design. It defines fields for raw component settings (label, options, ranges, `iconName`, `showStepper`) and interactive preview bindings. Contains an optional recursive `children: [InspectorBuilderItem]?` array for row container elements.
2. **`InspectorBuilderState`**: ObservableObject managing the active items list, selected item, drag tracking, and disk JSON serialization/deserialization. Implements recursive tree search algorithms (`findItem`, `updateItem`) to support editing and deleting nested children.
3. **`InspectorBuilderState.canvasWidth`**: Active width of the simulated inspector scrollview. Adjustable dynamically via the drag handle.
4. **`InspectorBuilderCanvasView`**: Splits the central area into a left-side scrollable Library (220pt width) and a centered workspace canvas with a dotted grid pattern. Integrates the vertical drag-resize handle.
5. **`LibraryCard`**: Card for each component in the library. Defines `.onDrag` to start dragging, and a "+" button.
6. **`CanvasRowContainer`**: Wraps the live rendered component inside the canvas list, managing reorder dragging (`CanvasRowDropDelegate`), highlights, and deletion. Resolves bindings dynamically by `itemID`.
7. **`MiniCanvasRowContainer`**: A compact, floating-overlay wrapper for horizontal child components inside rows. Supports horizontal drag-reordering (`MiniCanvasRowDropDelegate`). Resolves bindings dynamically by `childID`.
8. **`MiniComponentPreview`**: Renders child fields in an inline layout format (suppresses labels to maximize input layout widths).
9. **`InspectorBuilderSidebarView`**: Shows configuration options for the selected component using `ComponentSpecificConfigView` (styled using inspector textfields and steppers), or lists preset buttons if nothing is selected.

---

## 🔗 Integrated Code Links

* [InspectorBuilderView.swift](../Example/Sources/InspectorBuilderView.swift) — State and view declarations.
* [RootView.swift](../Example/Sources/RootView.swift) — Integrates sidebar selection and launches canvas detail view.
