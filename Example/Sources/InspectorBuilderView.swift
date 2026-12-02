import SwiftUI
import InspectorKit
import DesignSystem
import AppKit

// MARK: - Model

public struct InspectorBuilderItem: Identifiable, Codable, Equatable {
  public enum ComponentType: String, Codable, CaseIterable {
    case section = "Section Header"
    case subsection = "Subsection Header"
    case labelValue = "Label + Value Row"
    case textField = "Text Field Row"
    case slider = "Slider Row"
    case intSlider = "Int Slider Row"
    case stepper = "Stepper Row"
    case dropdown = "Dropdown Row"
    case colorFill = "Color Fill Row"
    case blendModeOpacity = "Blend Mode & Opacity"
    case generateButton = "Generate Button"
    case row = "Inspector Row"
    case transformFields = "Transform Fields"
    case dimensionFields = "Dimension Fields"
    case cornerFields = "Corner Fields"
    case gaugeRow = "Gauge Row"
    case segmentControl = "Segment Control"
    case toggleChip = "Toggle Chip Row"
    case tagInput = "Tag Input Row"
    case layerStyle = "Layer Style Row"
    case button = "Inspector Button"
    case aspectPicker = "Aspect Ratio Picker"
    case chip = "Inspector Chip"
    case textEditor = "Text Editor"
    case textBlock = "Text Block"

    public var icon: String {
      switch self {
      case .section: "square.text.square"
      case .subsection: "text.alignleft"
      case .labelValue: "doc.plaintext"
      case .textField: "character.cursor.ibeam"
      case .slider: "slider.horizontal.3"
      case .intSlider: "slider.horizontal.below.line.image"
      case .stepper: "plusminus.circle"
      case .dropdown: "chevron.down.square"
      case .colorFill: "paintpalette"
      case .blendModeOpacity: "droplet"
      case .generateButton: "sparkles"
      case .row: "arrow.left.and.right.square"
      case .transformFields: "arrow.up.and.down.and.arrow.left.and.right"
      case .dimensionFields: "arrow.up.and.down.square"
      case .cornerFields: "square.dashed.and.line.vertical.and.angle"
      case .gaugeRow: "gauge.with.needle"
      case .segmentControl: "rectangle.split.3x1"
      case .toggleChip: "tag"
      case .tagInput: "tag.fill"
      case .layerStyle: "paintbrush.pointed"
      case .button: "hand.tap"
      case .aspectPicker: "aspectratio"
      case .chip: "tag"
      case .textEditor: "doc.text.fill"
      case .textBlock: "text.justify.left"
      }
    }
  }

  public var id: UUID
  public var type: ComponentType

  // Configurations
  public var label: String
  public var stringValue: String
  public var options: [String]
  public var minVal: Double
  public var maxVal: Double
  public var stepVal: Double

  // Local interactive states
  public var currentStringValue: String
  public var currentDoubleValue: Double
  public var currentIntValue: Int
  public var currentBoolValue: Bool
  public var currentColorHex: String
  
  // Nested child items for horizontal layouts
  public var children: [InspectorBuilderItem]? = nil
  
  // Custom API configurations
  public var iconName: String? = nil
  public var showStepper: Bool? = nil

  // Coordinates, rotation, locks, and sets
  public var xValue: Int? = nil
  public var yValue: Int? = nil
  public var rotationValue: Int? = nil
  public var flippedH: Bool? = nil
  public var flippedV: Bool? = nil
  public var isAspectRatioLocked: Bool? = nil
  public var optionsSet: [String]? = nil

  public static func makeDefault(type: ComponentType) -> InspectorBuilderItem {
    let id = UUID()
    switch type {
    case .section:
      return InspectorBuilderItem(
        id: id, type: type, label: "Hero Parameters", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .subsection:
      return InspectorBuilderItem(
        id: id, type: type, label: "Secondary Details", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: "", showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .labelValue:
      return InspectorBuilderItem(
        id: id, type: type, label: "Scale Factor", stringValue: "1.0x", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "1.0x",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .textField:
      return InspectorBuilderItem(
        id: id, type: type, label: "Entity Name", stringValue: "Type here...", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Skywalker",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: "", showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .slider:
      return InspectorBuilderItem(
        id: id, type: type, label: "Field Intensity", stringValue: "%.2f", options: [],
        minVal: 0.0, maxVal: 1.0, stepVal: 0.05, currentStringValue: "%.2f",
        currentDoubleValue: 0.75, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .intSlider:
      return InspectorBuilderItem(
        id: id, type: type, label: "Feather Amount", stringValue: "", options: [],
        minVal: 0, maxVal: 50, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 15, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .stepper:
      return InspectorBuilderItem(
        id: id, type: type, label: "Grid Subdivision", stringValue: "", options: [],
        minVal: 1, maxVal: 64, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 8, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: "", showStepper: true,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .dropdown:
      return InspectorBuilderItem(
        id: id, type: type, label: "Interpolation", stringValue: "Bilinear",
        options: ["Nearest Neighbor", "Bilinear", "Bicubic", "Lanczos"],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Bilinear",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: "", showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .colorFill:
      return InspectorBuilderItem(
        id: id, type: type, label: "Glow Color", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 100, currentBoolValue: true, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .blendModeOpacity:
      return InspectorBuilderItem(
        id: id, type: type, label: "Layer Blend", stringValue: "Normal", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Normal",
        currentDoubleValue: 0, currentIntValue: 80, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .generateButton:
      return InspectorBuilderItem(
        id: id, type: type, label: "Apply Effects", stringValue: "sparkles", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "sparkles",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .row:
      return InspectorBuilderItem(
        id: id, type: type, label: "Horizontal Group", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: [], iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .transformFields:
      return InspectorBuilderItem(
        id: id, type: type, label: "Transform", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: 120, yValue: 80, rotationValue: 0, flippedH: false, flippedV: false, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .dimensionFields:
      return InspectorBuilderItem(
        id: id, type: type, label: "Dimensions", stringValue: "720", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "1280",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: false, optionsSet: nil
      )
    case .cornerFields:
      return InspectorBuilderItem(
        id: id, type: type, label: "Corners", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Rounded",
        currentDoubleValue: 0, currentIntValue: 8, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .gaugeRow:
      return InspectorBuilderItem(
        id: id, type: type, label: "Intensity Gauge", stringValue: "%.1f", options: [],
        minVal: 0.0, maxVal: 2.0, stepVal: 0.1, currentStringValue: "",
        currentDoubleValue: 0.8, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .segmentControl:
      return InspectorBuilderItem(
        id: id, type: type, label: "Text Align", stringValue: "", options: ["Left", "Center", "Right"],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Center",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .toggleChip:
      return InspectorBuilderItem(
        id: id, type: type, label: "Format", stringValue: "", options: ["SVG", "PNG", "JPEG"],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "SVG",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .tagInput:
      return InspectorBuilderItem(
        id: id, type: type, label: "Keywords", stringValue: "+ tag...", options: ["Vintage", "Art Deco", "Modern"],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: ["Vintage"]
      )
    case .layerStyle:
      return InspectorBuilderItem(
        id: id, type: type, label: "Styles", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Glassmorphism Card Style",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .button:
      return InspectorBuilderItem(
        id: id, type: type, label: "Draft with AI", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: "sparkles", showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .aspectPicker:
      return InspectorBuilderItem(
        id: id, type: type, label: "Aspect Ratio", stringValue: "1:1", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "1:1",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .chip:
      return InspectorBuilderItem(
        id: id, type: type, label: "Tag", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: "xmark", showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .textEditor:
      return InspectorBuilderItem(
        id: id, type: type, label: "Description", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Type multi-line text here...",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    case .textBlock:
      return InspectorBuilderItem(
        id: id, type: type, label: "Source paragraph", stringValue: "", options: [],
        minVal: 0, maxVal: 100, stepVal: 1, currentStringValue: "Large read-only block of text here...",
        currentDoubleValue: 0, currentIntValue: 0, currentBoolValue: false, currentColorHex: "4A60B2",
        children: nil, iconName: nil, showStepper: nil,
        xValue: nil, yValue: nil, rotationValue: nil, flippedH: nil, flippedV: nil, isAspectRatioLocked: nil, optionsSet: nil
      )
    }
  }
}

// MARK: - State Management

public class InspectorBuilderState: ObservableObject {
  @Published public var items: [InspectorBuilderItem] = [] {
    didSet {
      saveToDisk()
    }
  }
  @Published public var selectedItemID: UUID? = nil
  @Published public var hideChrome: Bool = false
  @Published public var canvasWidth: CGFloat = 320.0

  // Drag and drop tracking
  @Published public var draggedItem: InspectorBuilderItem? = nil
  @Published public var draggedLibraryType: InspectorBuilderItem.ComponentType? = nil
  @Published public var tempInsertedItemID: UUID? = nil
  @Published public var draggedChildItem: InspectorBuilderItem? = nil
  @Published public var draggedChildParentID: UUID? = nil

  public init() {
    loadFromDisk()
    if items.isEmpty {
      loadDefaultLayout()
    }
  }

  public func getPersistenceURL() -> URL {
    let paths = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)
    let directory = paths[0].appendingPathComponent("com.example.inspectorkit.mac")
    return directory.appendingPathComponent("inspector_builder_designs.json")
  }

  public func saveToDisk() {
    do {
      let data = try JSONEncoder().encode(items)
      let fileURL = getPersistenceURL()
      try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
      try data.write(to: fileURL)
      print("Saved designs to: \(fileURL.path)")
    } catch {
      print("Error saving designs: \(error)")
    }
  }

  public func loadFromDisk() {
    let fileURL = getPersistenceURL()
    guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
    do {
      let data = try Data(contentsOf: fileURL)
      let decoded = try JSONDecoder().decode([InspectorBuilderItem].self, from: data)
      self.items = decoded
      print("Loaded designs from disk successfully.")
    } catch {
      print("Error loading designs: \(error)")
    }
  }

  public func loadDefaultLayout() {
    var items: [InspectorBuilderItem] = [
      InspectorBuilderItem.makeDefault(type: .section),
      InspectorBuilderItem.makeDefault(type: .textField),
      InspectorBuilderItem.makeDefault(type: .slider),
      InspectorBuilderItem.makeDefault(type: .dropdown),
      InspectorBuilderItem.makeDefault(type: .colorFill)
    ]
    items[0].label = "Hero Parameters"
    items[1].label = "Hero Name"
    items[1].currentStringValue = "Skywalker"
    items[2].label = "Force Level"
    items[2].currentDoubleValue = 0.85
    items[3].label = "Lightsaber Color"
    items[3].options = ["Blue", "Green", "Red", "Purple", "Yellow"]
    items[3].currentStringValue = "Green"
    items[4].label = "Aura Glow"
    items[4].currentColorHex = "00FF00"

    self.items = items
    self.selectedItemID = nil
  }

  public func loadPhotoPreset() {
    var items: [InspectorBuilderItem] = [
      InspectorBuilderItem.makeDefault(type: .section),
      InspectorBuilderItem.makeDefault(type: .dropdown),
      InspectorBuilderItem.makeDefault(type: .slider),
      InspectorBuilderItem.makeDefault(type: .intSlider),
      InspectorBuilderItem.makeDefault(type: .stepper),
      InspectorBuilderItem.makeDefault(type: .colorFill),
      InspectorBuilderItem.makeDefault(type: .generateButton)
    ]
    items[0].label = "Photo Adjustments"
    items[1].label = "Preset Filter"
    items[1].options = ["None", "Vivid", "Mono", "Dramatic", "Vintage"]
    items[1].currentStringValue = "None"

    items[2].label = "Exposure"
    items[2].minVal = -3.0
    items[2].maxVal = 3.0
    items[2].currentDoubleValue = 0.0
    items[2].stringValue = "%.1f"

    items[3].label = "Contrast"
    items[3].minVal = -100.0
    items[3].maxVal = 100.0
    items[3].currentIntValue = 10

    items[4].label = "Vignette"
    items[4].minVal = 0.0
    items[4].maxVal = 100.0
    items[4].stepVal = 5.0
    items[4].currentIntValue = 15

    items[5].label = "Overlay Tint"
    items[5].currentColorHex = "FF9900"

    items[6].label = "Export Photo"
    items[6].stringValue = "arrow.down.doc.fill"

    self.items = items
    self.selectedItemID = nil
  }

  public func loadTypographyPreset() {
    var items: [InspectorBuilderItem] = [
      InspectorBuilderItem.makeDefault(type: .section),
      InspectorBuilderItem.makeDefault(type: .textField),
      InspectorBuilderItem.makeDefault(type: .stepper),
      InspectorBuilderItem.makeDefault(type: .slider),
      InspectorBuilderItem.makeDefault(type: .dropdown),
      InspectorBuilderItem.makeDefault(type: .generateButton)
    ]
    items[0].label = "Typography Settings"
    items[1].label = "Custom Text"
    items[1].currentStringValue = "Design tools rock!"

    items[2].label = "Font Size"
    items[2].minVal = 8.0
    items[2].maxVal = 120.0
    items[2].stepVal = 1.0
    items[2].currentIntValue = 24

    items[3].label = "Line Spacing"
    items[3].minVal = 0.5
    items[3].maxVal = 5.0
    items[3].currentDoubleValue = 1.2
    items[3].stringValue = "%.1f"

    items[4].label = "Font Weight"
    items[4].options = ["Light", "Regular", "Medium", "Semibold", "Bold", "Black"]
    items[4].currentStringValue = "Regular"

    items[5].label = "Apply Text Style"
    items[5].stringValue = "checkmark.circle.fill"

    self.items = items
    self.selectedItemID = nil
  }

  public func clearAll() {
    self.items = []
    self.selectedItemID = nil
  }

  // Recursive helpers for Horizontal Row children
  public func findItem(id: UUID) -> InspectorBuilderItem? {
    for item in items {
      if item.id == id { return item }
      if let children = item.children {
        for child in children {
          if child.id == id { return child }
        }
      }
    }
    return nil
  }

  public func updateItem(id: UUID, newValue: InspectorBuilderItem) {
    for idx in 0..<items.count {
      if items[idx].id == id {
        items[idx] = newValue
        return
      }
      if var children = items[idx].children {
        if let childIdx = children.firstIndex(where: { $0.id == id }) {
          children[childIdx] = newValue
          items[idx].children = children
          return
        }
      }
    }
  }

  public func deleteChild(id: UUID, parentID: UUID) {
    if selectedItemID == id {
      selectedItemID = nil
    }
    if let parentIdx = items.firstIndex(where: { $0.id == parentID }),
       var children = items[parentIdx].children {
      children.removeAll(where: { $0.id == id })
      items[parentIdx].children = children
    }
  }

  public func deleteItem(id: UUID) {
    if selectedItemID == id {
      selectedItemID = nil
    }
    if items.contains(where: { $0.id == id }) {
      items.removeAll(where: { $0.id == id })
      return
    }
    for idx in 0..<items.count {
      if var children = items[idx].children {
        if children.contains(where: { $0.id == id }) {
          children.removeAll(where: { $0.id == id })
          items[idx].children = children
          return
        }
      }
    }
  }

  public func addChildToRow(parentID: UUID, type: InspectorBuilderItem.ComponentType) {
    let newChild = InspectorBuilderItem.makeDefault(type: type)
    if let parentIdx = items.firstIndex(where: { $0.id == parentID }) {
      var children = items[parentIdx].children ?? []
      children.append(newChild)
      items[parentIdx].children = children
      selectedItemID = newChild.id
    }
  }
}

// MARK: - Main Canvas Detail View

public struct InspectorBuilderCanvasView: View {
  @EnvironmentObject var state: InspectorBuilderState
  @Environment(\.design) var ds
  @State private var dragStartWidth: CGFloat = 320.0

  public init() {}

  public var body: some View {
    HStack(spacing: 0) {
      // 1. Library sidebar (hidden when chrome is disabled)
      if !state.hideChrome {
        LibraryView()
          .frame(width: 220)
          .background(Color(NSColor.windowBackgroundColor))

        Divider()
      }

      // 2. Interactive Canvas Editor
      VStack(spacing: 0) {
        // Toolbar for file path / clear actions
        HStack {
          Text(state.hideChrome ? "Live Inspector Preview" : "Inspector Design Tool Canvas")
            .font(.headline)
            .foregroundStyle(ds.colors.textPrimary)
          
          Spacer()
          
          // Toggle Editor Chrome Button (always visible so user can escape preview mode)
          InspectorButton(
            state.hideChrome ? "Show Editor Chrome" : "Hide Editor Chrome",
            icon: state.hideChrome ? "eye.fill" : "eye.slash.fill"
          ) {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
              state.hideChrome.toggle()
              if state.hideChrome {
                state.selectedItemID = nil // deselect when previewing
              }
            }
          }
          .padding(.trailing, state.hideChrome ? 0 : 8)
          
          if !state.hideChrome {
            InspectorButton("Clear Canvas", icon: "trash", role: .destructive) {
              withAnimation {
                state.clearAll()
              }
            }
            .padding(.trailing, 8)
            
            InspectorButton("Reset", icon: "arrow.counterclockwise") {
              withAnimation {
                state.loadDefaultLayout()
              }
            }
          }
        }
        .padding(12)
        .background(Color(NSColor.controlBackgroundColor))
        
        Divider()
        
        // Dotted canvas workspace containing the preview frame
        ZStack {
          // Drawing the dotted grid
          Canvas { context, size in
            let dotSize: CGFloat = 2
            let spacing: CGFloat = 20
            var x: CGFloat = 0
            while x < size.width {
              var y: CGFloat = 0
              while y < size.height {
                context.fill(
                  Path(ellipseIn: CGRect(x: x, y: y, width: dotSize, height: dotSize)),
                  with: .color(.secondary.opacity(0.18))
                )
                y += spacing
              }
              x += spacing
            }
          }
          .background(Color(NSColor.underPageBackgroundColor))
          .ignoresSafeArea()

          // The virtual Inspector Pane preview (styled flush, matching macOS specs)
          HStack(spacing: 0) {
            ScrollView {
              VStack(alignment: .leading, spacing: 8) { // Spacing 8 matches InspectorGroup
                if state.items.isEmpty {
                  VStack(spacing: 16) {
                    Image(systemName: "plus.square.dashed")
                      .font(.system(size: 40))
                      .foregroundStyle(.tertiary)
                    Text("Empty Inspector Panel")
                      .font(.headline)
                      .foregroundStyle(.secondary)
                    Text("Drag components from the library or click the '+' icons to start building.")
                      .font(.caption)
                      .foregroundStyle(.tertiary)
                      .multilineTextAlignment(.center)
                      .padding(.horizontal, 20)
                  }
                  .frame(minHeight: 300)
                  .frame(maxWidth: .infinity)
                } else {
                  ForEach(state.items) { item in
                    CanvasRowContainer(itemID: item.id)
                  }
                }
              }
              .padding(14) // Flush 14pt padding matching real sidebar
              .frame(width: state.canvasWidth)
              .background(Color(NSColor.windowBackgroundColor))
              .border(Color(white: 0.5, opacity: 0.15), width: 1)
            }
            .frame(width: state.canvasWidth)
            
            // Resize Handle
            if !state.hideChrome {
              Rectangle()
                .fill(ds.colors.textSecondary.opacity(0.2))
                .frame(width: 4, height: 60)
                .cornerRadius(2)
                .padding(.horizontal, 4)
                .contentShape(Rectangle())
                .onHover { isOver in
                  if isOver {
                    NSCursor.resizeLeftRight.set()
                  } else {
                    NSCursor.arrow.set()
                  }
                }
                .gesture(
                  DragGesture(minimumDistance: 0)
                    .onChanged { value in
                      if dragStartWidth == 0.0 {
                        dragStartWidth = state.canvasWidth
                      }
                      let newWidth = dragStartWidth + value.translation.width
                      state.canvasWidth = max(200, min(newWidth, 600))
                    }
                    .onEnded { _ in
                      dragStartWidth = 0.0
                    }
                )
            }
          }
          .padding(.vertical, 40)
          .onDrop(of: [.text], delegate: CanvasBackgroundDropDelegate(items: $state.items, draggedItem: $state.draggedItem, state: state))
        }
      }
    }
  }
}

// MARK: - Library View

private struct LibraryView: View {
  @EnvironmentObject var state: InspectorBuilderState
  @Environment(\.design) var ds

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Inspector Component Library")
        .font(ds.typography.headline)
        .foregroundStyle(ds.colors.textPrimary)
        .padding(.horizontal, 12)
        .padding(.top, 16)
        .padding(.bottom, 4)
      
      Text("Drag to Canvas or click '+' to append")
        .font(.system(size: 10))
        .foregroundStyle(ds.colors.textTertiary)
        .padding(.horizontal, 12)
        .padding(.bottom, 12)

      Divider()

      ScrollView {
        VStack(spacing: 8) {
          ForEach(InspectorBuilderItem.ComponentType.allCases, id: \.rawValue) { type in
            LibraryCard(type: type)
          }
        }
        .padding(12)
      }
    }
  }
}

private struct LibraryCard: View {
  let type: InspectorBuilderItem.ComponentType
  @EnvironmentObject var state: InspectorBuilderState
  @Environment(\.design) var ds
  @State private var isHovered = false

  var body: some View {
    HStack(spacing: 10) {
      Image(systemName: type.icon)
        .font(.system(size: 14))
        .foregroundStyle(ds.colors.accent)
        .frame(width: 24, height: 24)
        .background(
          RoundedRectangle(cornerRadius: 6)
            .fill(ds.colors.accent.opacity(0.1))
        )

      VStack(alignment: .leading, spacing: 1) {
        Text(type.rawValue)
          .font(.system(size: 11, weight: .semibold))
          .foregroundStyle(ds.colors.textPrimary)
        Text(shortDescription(for: type))
          .font(.system(size: 9))
          .foregroundStyle(ds.colors.textSecondary)
          .lineLimit(1)
      }

      Spacer()

      Button {
        withAnimation {
          let typeToInsert = type
          if let selectedID = state.selectedItemID,
             let parentRow = state.findItem(id: selectedID),
             parentRow.type == .row {
            // A row is selected! Add it as a child instead of root level.
            if typeToInsert != .row && typeToInsert != .section && typeToInsert != .subsection {
              state.addChildToRow(parentID: parentRow.id, type: typeToInsert)
              return
            }
          }
          // Otherwise, append to canvas root
          let newItem = InspectorBuilderItem.makeDefault(type: typeToInsert)
          state.items.append(newItem)
          state.selectedItemID = newItem.id
        }
      } label: {
        Image(systemName: "plus.circle.fill")
          .font(.system(size: 13))
          .foregroundStyle(isHovered ? ds.colors.accent : ds.colors.textTertiary)
      }
      .buttonStyle(.plain)
    }
    .padding(8)
    .background(
      RoundedRectangle(cornerRadius: 8)
        .fill(Color(NSColor.controlBackgroundColor))
    )
    .overlay(
      RoundedRectangle(cornerRadius: 8)
        .stroke(isHovered ? ds.colors.accent.opacity(0.3) : Color.black.opacity(0.05), lineWidth: 1)
    )
    .onHover { hovering in
      isHovered = hovering
    }
    .onDrag {
      state.draggedLibraryType = type
      return NSItemProvider(object: NSString(string: "library:\(type.rawValue)"))
    }
  }

  private func shortDescription(for type: InspectorBuilderItem.ComponentType) -> String {
    switch type {
    case .section: "Primary group header"
    case .subsection: "Indented subsection title"
    case .labelValue: "Static readout pair"
    case .textField: "Standard text editing box"
    case .slider: "Double slider with format"
    case .intSlider: "Int slider with readout"
    case .stepper: "Edit stepper + scrubber"
    case .dropdown: "Menu dropdown selection"
    case .colorFill: "Color well row + hex + opacity"
    case .blendModeOpacity: "Drop-down + Opacity stepper"
    case .generateButton: "Generate action button"
    case .row: "Horizontal container row"
    case .transformFields: "Coordinates, rotation & flips"
    case .dimensionFields: "Width, height & lock ratio"
    case .cornerFields: "Shape selector & radius stepper"
    case .gaugeRow: "Accessory circular progress gauge"
    case .segmentControl: "Segmented tab button picker"
    case .toggleChip: "Multi-select option pills"
    case .tagInput: "Faceted tag chips + type-to-add"
    case .layerStyle: "Visual layer style row preset"
    case .button: "Plain or prominent action button"
    case .aspectPicker: "Visual aspect ratio picker cards"
    case .chip: "Label chip with dismiss option"
    case .textEditor: "Multi-line text editor"
    case .textBlock: "Large read-only text block"
    }
  }
}

// MARK: - Canvas Row Container (Handles selection, hover states, deleting & drag handles)

private struct CanvasRowContainer: View {
  let itemID: UUID
  @EnvironmentObject var state: InspectorBuilderState
  @Environment(\.design) var ds
  @State private var isHovered = false

  var body: some View {
    let isSelected = state.selectedItemID == itemID
    
    if let item = state.findItem(id: itemID) {
      let itemBinding = Binding<InspectorBuilderItem>(
        get: {
          state.findItem(id: itemID) ?? InspectorBuilderItem.makeDefault(type: .section)
        },
        set: { newValue in
          state.updateItem(id: itemID, newValue: newValue)
        }
      )
      
      // Dynamic top padding to recreate realistic spacing and grouping of section headers
      let topPadding: CGFloat = {
        switch item.type {
        case .section: return 6
        case .subsection: return 4
        default: return 0
        }
      }()

      ZStack(alignment: .leading) {
        // Live component preview (flush layout, no compression/deformation)
        LiveComponentPreview(item: itemBinding)
          .padding(.horizontal, 2)
          .padding(.vertical, 1)
          .frame(maxWidth: .infinity, alignment: .leading)

        // Overlay outline indicating focus (does not squish components) - only active if chrome is shown
        if !state.hideChrome {
          RoundedRectangle(cornerRadius: 6)
            .stroke(isSelected ? ds.colors.accent : (isHovered ? Color.gray.opacity(0.3) : Color.clear), lineWidth: 1.5)
            .padding(.horizontal, -2)
            .padding(.vertical, -1)
            .allowsHitTesting(false)
        }
      }
      .overlay(alignment: .topTrailing) {
        // Floating control panel overlay (reorder and trash) - only active if chrome is shown
        if !state.hideChrome && (isHovered || isSelected) {
          HStack(spacing: 2) {
            Image(systemName: "line.3.horizontal")
              .font(.system(size: 8, weight: .bold))
              .foregroundStyle(.white)
              .padding(3)
              .background(ds.colors.accent)
              .cornerRadius(3)
              .onHover { isOver in
                if isOver {
                  NSCursor.openHand.set()
                } else {
                  NSCursor.arrow.set()
                }
              }

            Button {
              withAnimation {
                state.deleteItem(id: item.id)
              }
            } label: {
              Image(systemName: "trash.fill")
                .font(.system(size: 8))
                .foregroundStyle(.white)
                .padding(3)
                .background(Color.red)
                .cornerRadius(3)
            }
            .buttonStyle(.plain)
          }
          .offset(x: 2, y: -8)
        }
      }
      .padding(.top, topPadding)
      .contentShape(Rectangle())
      .onTapGesture {
        if !state.hideChrome {
          state.selectedItemID = item.id
        }
      }
      .onHover { hovering in
        if !state.hideChrome {
          isHovered = hovering
        } else {
          isHovered = false
        }
      }
      .onDrag {
        if state.hideChrome {
          return NSItemProvider()
        }
        state.draggedItem = item
        return NSItemProvider(object: NSString(string: "canvas:\(item.id.uuidString)"))
      }
      .onDrop(of: [.text], delegate: CanvasRowDropDelegate(item: item, items: $state.items, draggedItem: $state.draggedItem, state: state))
    }
  }
}

// MARK: - Live Preview Rendering of Components

private struct LiveComponentPreview: View {
  @Binding var item: InspectorBuilderItem
  @EnvironmentObject var state: InspectorBuilderState
  @Environment(\.design) var ds

  var body: some View {
    switch item.type {
    case .section:
      InspectorSection(item.label) {
        if !item.stringValue.isEmpty {
          if NSImage(systemSymbolName: item.stringValue, accessibilityDescription: nil) != nil {
            Image(systemName: item.stringValue)
              .font(.system(size: 10))
              .foregroundStyle(.secondary)
          } else {
            Text(item.stringValue)
              .font(.system(size: 10))
              .foregroundStyle(.secondary)
          }
        }
      }
    case .subsection:
      if let icon = item.iconName, !icon.isEmpty {
        SubsectionHeader(item.label) {
          Button {
            print("Subsection action clicked!")
          } label: {
            Image(systemName: icon)
              .font(.system(size: 9))
              .foregroundStyle(ds.colors.textSecondary)
          }
          .buttonStyle(.plain)
        }
      } else if !item.stringValue.isEmpty {
        SubsectionHeader(item.label) {
          InspectorPlusButton {
            print("Subsection action clicked!")
          }
        }
      } else {
        SubsectionHeader(item.label)
      }
    case .labelValue:
      InspectorRow(label: item.label, value: item.currentStringValue)
    case .textField:
      InspectorTextField(label: item.label, placeholder: item.stringValue, icon: item.iconName, value: $item.currentStringValue)
    case .slider:
      SliderRow(label: item.label, value: $item.currentDoubleValue, range: item.minVal...item.maxVal, format: item.stringValue)
    case .intSlider:
      IntSliderRow(label: item.label, value: item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal)) {
        item.currentIntValue = $0
      }
    case .stepper:
      if item.showStepper ?? true {
        if let icon = item.iconName, !icon.isEmpty {
          StepperRow(value: $item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal), step: Int(item.stepVal)) {
            Image(systemName: icon)
          }
        } else {
          StepperRow(label: item.label, value: $item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal), step: Int(item.stepVal))
        }
      } else {
        HStack {
          if let icon = item.iconName, !icon.isEmpty {
            Image(systemName: icon)
              .font(ds.typography.caption)
              .foregroundStyle(ds.colors.textSecondary)
          } else {
            Text(item.label)
              .font(ds.typography.caption)
              .foregroundStyle(ds.colors.textSecondary)
          }
          Spacer()
          DragStepperField(label: "", value: $item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal), step: Int(item.stepVal), showStepper: false)
            .frame(width: 60)
        }
      }
    case .dropdown:
      let opts = item.options.isEmpty ? ["None"] : item.options
      InspectorDropdown(icon: item.iconName, selection: $item.currentStringValue, options: opts)
    case .colorFill:
      ColorFillRowPreview(item: $item)
    case .blendModeOpacity:
      BlendModeOpacityRow(blendMode: $item.currentStringValue, opacity: $item.currentIntValue)
    case .generateButton:
      GenerateButton(label: item.label, icon: item.stringValue) {
        print("Tapped custom button!")
      }
    case .row:
      InspectorRow {
        HStack(spacing: 8) {
          if let children = item.children, !children.isEmpty {
            ForEach(children) { child in
              MiniCanvasRowContainer(childID: child.id, parentID: item.id)
            }
          } else if !state.hideChrome {
            HStack {
              Spacer()
              Image(systemName: "plus.square.dashed")
                .font(.system(size: 14))
              Text("Drag fields here to stack horizontally")
                .font(.system(size: 10))
              Spacer()
            }
            .foregroundStyle(.secondary.opacity(0.7))
            .padding(.vertical, 12)
            .background(
              RoundedRectangle(cornerRadius: 6)
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [4]))
                .fill(Color.secondary.opacity(0.3))
            )
          }
        }
        .padding(.horizontal, state.hideChrome ? 0 : 4)
        .padding(.vertical, 0)
        .background(Color.clear)
        .cornerRadius(0)
        .contentShape(Rectangle())
        .onDrop(of: [.text], delegate: RowDropDelegate(parentID: item.id, items: $state.items, state: state))
      }
    case .transformFields:
      TransformFields(
        x: Binding(get: { item.xValue ?? 0 }, set: { item.xValue = $0 }),
        y: Binding(get: { item.yValue ?? 0 }, set: { item.yValue = $0 }),
        rotation: Binding(get: { item.rotationValue ?? 0 }, set: { item.rotationValue = $0 }),
        isFlippedHorizontal: Binding(get: { item.flippedH ?? false }, set: { item.flippedH = $0 }),
        isFlippedVertical: Binding(get: { item.flippedV ?? false }, set: { item.flippedV = $0 })
      )
    case .dimensionFields:
      DimensionFields(
        widthBinding: $item.currentStringValue,
        heightBinding: $item.stringValue,
        isAspectRatioLocked: Binding(get: { item.isAspectRatioLocked ?? false }, set: { item.isAspectRatioLocked = $0 })
      )
    case .cornerFields:
      CornerFields(
        cornerRadius: $item.currentIntValue,
        cornerShape: $item.currentStringValue
      )
    case .gaugeRow:
      GaugeRow(
        label: item.label,
        value: $item.currentDoubleValue,
        range: item.minVal...item.maxVal,
        format: item.stringValue.isEmpty ? "%.1f" : item.stringValue
      )
    case .segmentControl:
      let opts = item.options.isEmpty ? ["Left", "Center", "Right"] : item.options
      InspectorSegmentControl(
        selection: $item.currentStringValue,
        options: opts
      ) { option in
        if NSImage(systemSymbolName: option, accessibilityDescription: nil) != nil {
          Image(systemName: option)
            .font(.system(size: 11))
            .padding(.vertical, 4)
        } else {
          Text(option)
            .font(.system(size: 10, weight: .medium))
        }
      }
    case .toggleChip:
      let opts = item.options.isEmpty ? ["Draft", "Published", "Archived"] : item.options
      HStack(spacing: 6) {
        ForEach(opts, id: \.self) { opt in
          InspectorToggleChip(opt, isSelected: item.currentStringValue == opt) {
            item.currentStringValue = opt
          }
        }
      }
    case .tagInput:
      let selectionBinding = Binding<Set<String>>(
        get: { Set(item.optionsSet ?? ["Contemporary"]) },
        set: { item.optionsSet = Array($0) }
      )
      InspectorTagInput(
        options: item.options.isEmpty ? ["Mid-Century", "1980s", "Contemporary"] : item.options,
        selection: selectionBinding,
        placeholder: item.stringValue.isEmpty ? "+ add era…" : item.stringValue
      ) { newTag in
        if !item.options.contains(newTag) {
          item.options.append(newTag)
        }
      }
    case .layerStyle:
      LayerStyleRow(styleName: item.currentStringValue) {
        print("Swap layer style tapped!")
      }
    case .button:
      InspectorButton(
        item.label,
        icon: item.iconName,
        isProminent: item.currentBoolValue
      ) {
        print("Inspector button tapped!")
      }
    case .aspectPicker:
      VisualAspectPicker(selection: $item.currentStringValue)
    case .chip:
      InspectorChip(item.label, icon: item.iconName)
    case .textEditor:
      VStack(alignment: .leading, spacing: 4) {
        if !item.label.isEmpty {
          InspectorLabel(item.label)
        }
        DebouncedTextEditor(storeValue: item.currentStringValue) {
          item.currentStringValue = $0
        }
        .frame(minHeight: 60)
      }
    case .textBlock:
      VStack(alignment: .leading, spacing: 4) {
        if !item.label.isEmpty {
          InspectorLabel(item.label)
        }
        Text(item.currentStringValue)
          .font(ds.typography.caption)
          .foregroundStyle(ds.colors.textPrimary)
          .padding(8)
          .frame(maxWidth: .infinity, alignment: .leading)
          .background(ds.colors.inspectorFieldBackground)
          .cornerRadius(ds.radius.inspectorFieldCornerRadius)
      }
    }
  }
}

private struct ColorFillRowPreview: View {
  @Binding var item: InspectorBuilderItem
  @State private var colorSelected = false

  var body: some View {
    ColorFillRow(
      isOn: $item.currentBoolValue,
      color: Binding(
        get: { colorFromHex(item.currentColorHex) },
        set: { item.currentColorHex = hexFromColor($0) }
      ),
      opacity: $item.currentIntValue,
      isSelected: $colorSelected
    )
  }
}

// MARK: - Right Configuration Sidebar View (Built from Inspector components)

public struct InspectorBuilderSidebarView: View {
  @EnvironmentObject var state: InspectorBuilderState
  @Environment(\.design) var ds

  public init() {}

  public var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      if let selectedID = state.selectedItemID,
         let _ = state.findItem(id: selectedID) {
        
        let itemBinding = Binding<InspectorBuilderItem>(
          get: {
            state.findItem(id: selectedID) ?? InspectorBuilderItem.makeDefault(type: .section)
          },
          set: { newValue in
            state.updateItem(id: selectedID, newValue: newValue)
          }
        )
        
        InspectorSection("Component Settings") {
          InspectorGroup {
            InspectorRow(label: "Type", value: itemBinding.type.wrappedValue.rawValue)
            InspectorTextField(label: "Label", value: itemBinding.label)
          }
        }
        
        InspectorSection("Configuration") {
          InspectorGroup {
            ComponentSpecificConfigView(item: itemBinding)
          }
        }
        
        Spacer()
        
        Divider()
        
        InspectorButton(
          "Delete Component",
          icon: "trash",
          role: .destructive
        ) {
          withAnimation {
            state.deleteItem(id: selectedID)
          }
        }
        
      } else {
        // No item selected: general settings & layouts presets
        InspectorSection("Canvas Settings") {
          InspectorGroup {
            InspectorRow(label: "Components", value: "\(state.items.count)")
            
            if let persistencePath = state.getPersistenceURL().path.split(separator: "/").last {
              InspectorRow(label: "Saved File", value: String(persistencePath))
            }
          }
        }

        InspectorSection("Preset Templates") {
          InspectorGroup {
            InspectorButton("Load Hero Editor", icon: "person.crop.circle.fill") {
              withAnimation {
                state.loadDefaultLayout()
              }
            }
            .frame(maxWidth: .infinity)

            InspectorButton("Load Photo Adjustments", icon: "camera.fill") {
              withAnimation {
                state.loadPhotoPreset()
              }
            }
            .frame(maxWidth: .infinity)

            InspectorButton("Load Typography Settings", icon: "textformat") {
              withAnimation {
                state.loadTypographyPreset()
              }
            }
            .frame(maxWidth: .infinity)

          }
        }

        Spacer()
        
        VStack(alignment: .leading, spacing: 8) {
          Text("Instructions:")
            .font(.caption)
            .bold()
          Text("1. Click a component in the canvas to configure it here.\n2. Drag components in the canvas to reorder them.\n3. Edits persist automatically to the disk.")
            .font(.system(size: 9))
            .foregroundStyle(ds.colors.textSecondary)
        }
        .padding(8)
        .background(
          RoundedRectangle(cornerRadius: 8)
            .fill(Color(white: 0.5, opacity: 0.05))
        )
      }
    }
  }
}

// MARK: - Configuration Controls (Using Inspector Kit Components for styling!)

private struct ComponentSpecificConfigView: View {
  @Binding var item: InspectorBuilderItem

  var body: some View {
    switch item.type {
    case .section:
      InspectorTextField(label: "Sub-label", value: $item.stringValue)
      
    case .subsection:
      // Configure trailing action if not empty
      InspectorTextField(label: "Action", placeholder: "e.g., plus (optional)", value: $item.stringValue)
      
      let iconBinding = Binding<String>(
        get: { item.iconName ?? "" },
        set: { item.iconName = $0.isEmpty ? nil : $0 }
      )
      InspectorTextField(label: "Action Icon", placeholder: "SF Symbol name (optional)", value: iconBinding)
      
    case .labelValue:
      InspectorTextField(label: "Value Text", value: $item.currentStringValue)
      
    case .textField:
      InspectorTextField(label: "Placeholder", value: $item.stringValue)
      InspectorTextField(label: "Default Val", value: $item.currentStringValue)
      
      let iconBinding = Binding<String>(
        get: { item.iconName ?? "" },
        set: { item.iconName = $0.isEmpty ? nil : $0 }
      )
      InspectorTextField(label: "SF Symbol Icon", placeholder: "e.g., network (optional)", value: iconBinding)
      
    case .slider:
      InspectorTextField(label: "Format", placeholder: "e.g., %.2f", value: $item.stringValue)
      
      StepperRow(value: Binding(
        get: { Int(item.minVal * 10.0) },
        set: { item.minVal = Double($0) / 10.0 }
      ), range: -100...100) {
        Text("Min Value:").font(.system(size: 10))
      }
      
      StepperRow(value: Binding(
        get: { Int(item.maxVal * 10.0) },
        set: { item.maxVal = Double($0) / 10.0 }
      ), range: 1...1000) {
        Text("Max Value:").font(.system(size: 10))
      }
      
    case .intSlider:
      StepperRow(value: Binding(
        get: { Int(item.minVal) },
        set: { item.minVal = Double($0) }
      ), range: -100...100) {
        Text("Min Value:").font(.system(size: 10))
      }

      StepperRow(value: Binding(
        get: { Int(item.maxVal) },
        set: { item.maxVal = Double($0) }
      ), range: 1...1000) {
        Text("Max Value:").font(.system(size: 10))
      }
      
    case .stepper:
      let showStepperBinding = Binding<Bool>(
        get: { item.showStepper ?? true },
        set: { item.showStepper = $0 }
      )
      SleekToggle("Show Stepper Arrows", isOn: showStepperBinding)
      
      let iconBinding = Binding<String>(
        get: { item.iconName ?? "" },
        set: { item.iconName = $0.isEmpty ? nil : $0 }
      )
      InspectorTextField(label: "SF Symbol Icon", placeholder: "e.g., number.square (optional)", value: iconBinding)

      StepperRow(value: Binding(
        get: { Int(item.minVal) },
        set: { item.minVal = Double($0) }
      ), range: -1000...1000) {
        Text("Min Value:").font(.system(size: 10))
      }

      StepperRow(value: Binding(
        get: { Int(item.maxVal) },
        set: { item.maxVal = Double($0) }
      ), range: 1...10000) {
        Text("Max Value:").font(.system(size: 10))
      }

      StepperRow(value: Binding(
        get: { Int(item.stepVal) },
        set: { item.stepVal = Double($0) }
      ), range: 1...100) {
        Text("Step Size:").font(.system(size: 10))
      }
      
    case .dropdown:
      InspectorTextField(label: "Current Sel", value: $item.currentStringValue)
      
      let csvBinding = Binding<String>(
        get: { item.options.joined(separator: ", ") },
        set: {
          item.options = $0.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        }
      )
      InspectorTextField(label: "Options (CSV)", placeholder: "e.g. Normal, Multiply", value: csvBinding)
      
      let iconBinding = Binding<String>(
        get: { item.iconName ?? "" },
        set: { item.iconName = $0.isEmpty ? nil : $0 }
      )
      InspectorTextField(label: "SF Symbol Icon", placeholder: "e.g., droplet (optional)", value: iconBinding)
      
    case .colorFill:
      InspectorTextField(label: "Color Hex", value: $item.currentColorHex)
      
      StepperRow(value: $item.currentIntValue, range: 0...100) {
        Text("Opacity (%):").font(.system(size: 10))
      }
      
    case .blendModeOpacity:
      InspectorTextField(label: "Current Mode", value: $item.currentStringValue)
      
      StepperRow(value: $item.currentIntValue, range: 0...100) {
        Text("Opacity (%):").font(.system(size: 10))
      }
      
    case .generateButton:
      InspectorTextField(label: "Icon Symbol", placeholder: "SF Symbol name", value: $item.stringValue)
    case .row:
      Text("Horizontal Row layout. Select elements inside the row directly in the canvas to configure them, or drag template elements onto the row to populate it.")
        .font(.system(size: 10))
        .foregroundStyle(.secondary)
    case .transformFields:
      let xBinding = Binding<Int>(get: { item.xValue ?? 0 }, set: { item.xValue = $0 })
      let yBinding = Binding<Int>(get: { item.yValue ?? 0 }, set: { item.yValue = $0 })
      let rotBinding = Binding<Int>(get: { item.rotationValue ?? 0 }, set: { item.rotationValue = $0 })
      let fHBinding = Binding<Bool>(get: { item.flippedH ?? false }, set: { item.flippedH = $0 })
      let fVBinding = Binding<Bool>(get: { item.flippedV ?? false }, set: { item.flippedV = $0 })

      StepperRow(value: xBinding, range: -9999...9999) { Text("Position X:") }
      StepperRow(value: yBinding, range: -9999...9999) { Text("Position Y:") }
      StepperRow(value: rotBinding, range: -360...360) { Text("Rotation (°):") }
      SleekToggle("Flip Horizontal", isOn: fHBinding)
      SleekToggle("Flip Vertical", isOn: fVBinding)

    case .dimensionFields:
      let aspectBinding = Binding<Bool>(get: { item.isAspectRatioLocked ?? false }, set: { item.isAspectRatioLocked = $0 })
      InspectorTextField(label: "Width (W)", value: $item.currentStringValue)
      InspectorTextField(label: "Height (H)", value: $item.stringValue)
      SleekToggle("Lock Aspect Ratio", isOn: aspectBinding)

    case .cornerFields:
      InspectorTextField(label: "Corner Shape", placeholder: "Rounded, Cut, Squircle", value: $item.currentStringValue)
      StepperRow(value: $item.currentIntValue, range: 0...999) { Text("Radius (R):") }

    case .gaugeRow:
      InspectorTextField(label: "Format", placeholder: "e.g., %.1f", value: $item.stringValue)
      StepperRow(value: Binding(
        get: { Int(item.minVal * 10.0) },
        set: { item.minVal = Double($0) / 10.0 }
      ), range: -100...100) {
        Text("Min Value:").font(.system(size: 10))
      }
      StepperRow(value: Binding(
        get: { Int(item.maxVal * 10.0) },
        set: { item.maxVal = Double($0) / 10.0 }
      ), range: 1...1000) {
        Text("Max Value:").font(.system(size: 10))
      }

    case .segmentControl:
      InspectorTextField(label: "Selection", value: $item.currentStringValue)
      let csvBinding = Binding<String>(
        get: { item.options.joined(separator: ", ") },
        set: {
          item.options = $0.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        }
      )
      InspectorTextField(label: "Options (CSV)", placeholder: "e.g. Left, Center, Right", value: csvBinding)

    case .toggleChip:
      InspectorTextField(label: "Selection", value: $item.currentStringValue)
      let csvBinding = Binding<String>(
        get: { item.options.joined(separator: ", ") },
        set: {
          item.options = $0.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        }
      )
      InspectorTextField(label: "Options (CSV)", placeholder: "e.g. SVG, PNG, JPEG", value: csvBinding)

    case .tagInput:
      InspectorTextField(label: "Placeholder", placeholder: "+ add era…", value: $item.stringValue)
      let csvBinding = Binding<String>(
        get: { item.options.joined(separator: ", ") },
        set: {
          item.options = $0.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        }
      )
      InspectorTextField(label: "Options (CSV)", placeholder: "e.g. Vintage, Modern", value: csvBinding)
      let setBinding = Binding<String>(
        get: { (item.optionsSet ?? []).joined(separator: ", ") },
        set: {
          item.optionsSet = $0.components(separatedBy: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        }
      )
      InspectorTextField(label: "Selected (CSV)", placeholder: "e.g. Vintage", value: setBinding)

    case .layerStyle:
      InspectorTextField(label: "Style Name", value: $item.currentStringValue)

    case .button:
      InspectorTextField(label: "Button Title", value: $item.label)
      let iconBinding = Binding<String>(
        get: { item.iconName ?? "" },
        set: { item.iconName = $0.isEmpty ? nil : $0 }
      )
      InspectorTextField(label: "Button Icon", placeholder: "SF Symbol (optional)", value: iconBinding)
      SleekToggle("Prominent Style", isOn: $item.currentBoolValue)
    case .aspectPicker:
      Text("Visual Aspect Ratio Picker. Displays wireframe cards for 16:9, 4:3, 3:2, 1:1, 2:3, and 21:9. Selection binding uses 'currentStringValue'.")
        .font(.system(size: 9))
        .foregroundStyle(.secondary)
      InspectorTextField(label: "Selection", value: $item.currentStringValue)
    case .chip:
      InspectorTextField(label: "Chip Text", value: $item.label)
      let iconBinding = Binding<String>(
        get: { item.iconName ?? "" },
        set: { item.iconName = $0.isEmpty ? nil : $0 }
      )
      InspectorTextField(label: "Dismiss Icon", placeholder: "SF Symbol (e.g. xmark)", value: iconBinding)
    case .textEditor:
      InspectorTextField(label: "Label Text", value: $item.label)
      InspectorTextField(label: "Text Content", value: $item.currentStringValue)
    case .textBlock:
      InspectorTextField(label: "Label Text", value: $item.label)
      InspectorTextField(label: "Block Content", value: $item.currentStringValue)
    }
  }
}

// MARK: - Drag and Drop Delegates

struct CanvasRowDropDelegate: DropDelegate {
  let item: InspectorBuilderItem
  @Binding var items: [InspectorBuilderItem]
  @Binding var draggedItem: InspectorBuilderItem?
  let state: InspectorBuilderState

  func performDrop(info: DropInfo) -> Bool {
    state.tempInsertedItemID = nil
    state.draggedItem = nil
    state.draggedLibraryType = nil
    state.saveToDisk()
    return true
  }

  func dropEntered(info: DropInfo) {
    guard !state.hideChrome else { return }
    if let dragged = draggedItem {
      // Reordering existing item inside canvas
      if dragged.id != item.id {
        if let fromIndex = items.firstIndex(where: { $0.id == dragged.id }),
           let toIndex = items.firstIndex(where: { $0.id == item.id }) {
          withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            items.move(fromOffsets: IndexSet(integer: fromIndex), toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
          }
        }
      }
    } else if let type = state.draggedLibraryType {
      // Inserting library item into canvas
      if state.tempInsertedItemID == nil {
        let newItem = InspectorBuilderItem.makeDefault(type: type)
        state.tempInsertedItemID = newItem.id
        if let toIndex = items.firstIndex(where: { $0.id == item.id }) {
          withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            items.insert(newItem, at: toIndex)
          }
          state.selectedItemID = newItem.id
        }
      } else if let tempID = state.tempInsertedItemID,
                let tempIndex = items.firstIndex(where: { $0.id == tempID }),
                let toIndex = items.firstIndex(where: { $0.id == item.id }),
                tempIndex != toIndex {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
          items.move(fromOffsets: IndexSet(integer: tempIndex), toOffset: toIndex > tempIndex ? toIndex + 1 : toIndex)
        }
      }
    }
  }
}

struct CanvasBackgroundDropDelegate: DropDelegate {
  @Binding var items: [InspectorBuilderItem]
  @Binding var draggedItem: InspectorBuilderItem?
  let state: InspectorBuilderState

  func performDrop(info: DropInfo) -> Bool {
    state.tempInsertedItemID = nil
    state.draggedItem = nil
    state.draggedLibraryType = nil
    state.saveToDisk()
    return true
  }

  func dropEntered(info: DropInfo) {
    guard !state.hideChrome else { return }
    if let dragged = draggedItem {
      if let fromIndex = items.firstIndex(where: { $0.id == dragged.id }) {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
          items.move(fromOffsets: IndexSet(integer: fromIndex), toOffset: items.count)
        }
      }
    } else if let type = state.draggedLibraryType {
      if state.tempInsertedItemID == nil {
        let newItem = InspectorBuilderItem.makeDefault(type: type)
        state.tempInsertedItemID = newItem.id
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
          items.append(newItem)
        }
        state.selectedItemID = newItem.id
      } else if let tempID = state.tempInsertedItemID,
                let tempIndex = items.firstIndex(where: { $0.id == tempID }) {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
          items.move(fromOffsets: IndexSet(integer: tempIndex), toOffset: items.count)
        }
      }
    }
  }

  func dropExited(info: DropInfo) {
    if let tempID = state.tempInsertedItemID {
      withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
        if state.selectedItemID == tempID {
          state.selectedItemID = nil
        }
        items.removeAll(where: { $0.id == tempID })
      }
      state.tempInsertedItemID = nil
    }
  }
}

// MARK: - Mini Canvas Row Container (Horizontal Stacking)

private struct MiniCanvasRowContainer: View {
  let childID: UUID
  let parentID: UUID
  @EnvironmentObject var state: InspectorBuilderState
  @Environment(\.design) var ds
  @State private var isHovered = false

  var body: some View {
    let isSelected = state.selectedItemID == childID
    
    if let child = state.findItem(id: childID) {
      let childBinding = Binding<InspectorBuilderItem>(
        get: {
          state.findItem(id: childID) ?? InspectorBuilderItem.makeDefault(type: .section)
        },
        set: { newValue in
          state.updateItem(id: childID, newValue: newValue)
        }
      )
      
        ZStack(alignment: .leading) {
          MiniComponentPreview(item: childBinding)
            .padding(.horizontal, state.hideChrome ? 0 : 4)
            .padding(.vertical, 0)
            .background(Color.clear)
            .cornerRadius(0)
            .frame(maxWidth: .infinity, alignment: .leading)

        if !state.hideChrome {
          RoundedRectangle(cornerRadius: 4)
            .stroke(isSelected ? ds.colors.accent : (isHovered ? Color.gray.opacity(0.3) : Color.clear), lineWidth: 1)
            .allowsHitTesting(false)
        }
      }
      .overlay(alignment: .topTrailing) {
        if !state.hideChrome && (isHovered || isSelected) {
          HStack(spacing: 1) {
            Image(systemName: "line.3.horizontal")
              .font(.system(size: 6, weight: .bold))
              .foregroundStyle(.white)
              .padding(2)
              .background(ds.colors.accent)
              .cornerRadius(2)
              
            Button {
              withAnimation {
                state.deleteItem(id: child.id)
              }
            } label: {
              Image(systemName: "trash.fill")
                .font(.system(size: 6))
                .foregroundStyle(.white)
                .padding(2)
                .background(Color.red)
                .cornerRadius(2)
            }
            .buttonStyle(.plain)
          }
          .offset(x: 1, y: -6)
        }
      }
      .contentShape(Rectangle())
      .onTapGesture {
        if !state.hideChrome {
          state.selectedItemID = child.id
        }
      }
      .onHover { hovering in
        if !state.hideChrome {
          isHovered = hovering
        } else {
          isHovered = false
        }
      }
      .onDrag {
        if state.hideChrome {
          return NSItemProvider()
        }
        state.draggedChildItem = child
        state.draggedChildParentID = parentID
        return NSItemProvider(object: NSString(string: "child:\(child.id.uuidString)"))
      }
      .onDrop(of: [.text], delegate: MiniCanvasRowDropDelegate(child: child, parentID: parentID, state: state))
    }
  }
}

// MARK: - Mini Component Preview (renders inputs without squishing labels)

private struct MiniComponentPreview: View {
  @Binding var item: InspectorBuilderItem
  
  var body: some View {
    switch item.type {
    case .section, .subsection, .row:
      EmptyView() // No nested headers or rows in rows
    case .labelValue:
      HStack(spacing: 4) {
        Text(item.label)
          .font(.system(size: 9, weight: .semibold))
          .foregroundStyle(.secondary)
        Spacer()
        Text(item.currentStringValue)
          .font(.system(size: 9))
      }
    case .textField:
      InspectorTextField(label: "", placeholder: item.stringValue, icon: item.iconName, value: $item.currentStringValue)
    case .slider:
      SliderRow(label: "", value: $item.currentDoubleValue, range: item.minVal...item.maxVal, format: item.stringValue)
    case .intSlider:
      IntSliderRow(label: "", value: item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal)) {
        item.currentIntValue = $0
      }
    case .stepper:
      if item.showStepper ?? true {
        if let icon = item.iconName, !icon.isEmpty {
          StepperRow(value: $item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal), step: Int(item.stepVal)) {
            Image(systemName: icon)
          }
        } else {
          StepperRow(label: "", value: $item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal), step: Int(item.stepVal))
        }
      } else {
        DragStepperField(label: item.iconName ?? "", value: $item.currentIntValue, range: Int(item.minVal)...Int(item.maxVal), step: Int(item.stepVal), showStepper: false)
      }
    case .dropdown:
      let opts = item.options.isEmpty ? ["None"] : item.options
      InspectorDropdown(icon: item.iconName, selection: $item.currentStringValue, options: opts)
    case .colorFill:
      ColorFillRowPreview(item: $item)
    case .blendModeOpacity:
      BlendModeOpacityRow(blendMode: $item.currentStringValue, opacity: $item.currentIntValue)
    case .generateButton:
      GenerateButton(label: item.label, icon: item.stringValue) {
        print("Tapped custom button!")
      }
    case .transformFields:
      TransformFields(
        x: Binding(get: { item.xValue ?? 0 }, set: { item.xValue = $0 }),
        y: Binding(get: { item.yValue ?? 0 }, set: { item.yValue = $0 }),
        rotation: Binding(get: { item.rotationValue ?? 0 }, set: { item.rotationValue = $0 }),
        isFlippedHorizontal: Binding(get: { item.flippedH ?? false }, set: { item.flippedH = $0 }),
        isFlippedVertical: Binding(get: { item.flippedV ?? false }, set: { item.flippedV = $0 })
      )
    case .dimensionFields:
      DimensionFields(
        widthBinding: $item.currentStringValue,
        heightBinding: $item.stringValue,
        isAspectRatioLocked: Binding(get: { item.isAspectRatioLocked ?? false }, set: { item.isAspectRatioLocked = $0 })
      )
    case .cornerFields:
      CornerFields(
        cornerRadius: $item.currentIntValue,
        cornerShape: $item.currentStringValue
      )
    case .gaugeRow:
      GaugeRow(
        value: $item.currentDoubleValue,
        range: item.minVal...item.maxVal,
        format: item.stringValue.isEmpty ? "%.1f" : item.stringValue
      )
    case .segmentControl:
      let opts = item.options.isEmpty ? ["Left", "Center", "Right"] : item.options
      InspectorSegmentControl(
        selection: $item.currentStringValue,
        options: opts
      ) { option in
        if NSImage(systemSymbolName: option, accessibilityDescription: nil) != nil {
          Image(systemName: option)
            .font(.system(size: 11))
            .padding(.vertical, 4)
        } else {
          Text(option)
            .font(.system(size: 10, weight: .medium))
        }
      }
    case .toggleChip:
      let opts = item.options.isEmpty ? ["Draft", "Published", "Archived"] : item.options
      HStack(spacing: 4) {
        ForEach(opts, id: \.self) { opt in
          InspectorToggleChip(opt, isSelected: item.currentStringValue == opt) {
            item.currentStringValue = opt
          }
        }
      }
    case .tagInput:
      let selectionBinding = Binding<Set<String>>(
        get: { Set(item.optionsSet ?? ["Contemporary"]) },
        set: { item.optionsSet = Array($0) }
      )
      InspectorTagInput(
        options: item.options.isEmpty ? ["Mid-Century", "1980s", "Contemporary"] : item.options,
        selection: selectionBinding,
        placeholder: item.stringValue.isEmpty ? "+ add era…" : item.stringValue
      ) { newTag in
        if !item.options.contains(newTag) {
          item.options.append(newTag)
        }
      }
    case .layerStyle:
      LayerStyleRow(styleName: item.currentStringValue) {
        print("Swap layer style tapped!")
      }
    case .button:
      InspectorButton(
        item.label,
        icon: item.iconName,
        isProminent: item.currentBoolValue
      ) {
        print("Inspector button tapped!")
      }
    case .aspectPicker:
      VisualAspectPicker(selection: $item.currentStringValue)
    case .chip:
      InspectorChip(item.label, icon: item.iconName)
    case .textEditor:
      DebouncedTextEditor(storeValue: item.currentStringValue) {
        item.currentStringValue = $0
      }
      .frame(minHeight: 40)
    case .textBlock:
      Text(item.currentStringValue)
        .font(.system(size: 9))
        .foregroundStyle(.primary)
    }
  }
}

// MARK: - Drag and Drop Delegates for nested children

struct RowDropDelegate: DropDelegate {
  let parentID: UUID
  @Binding var items: [InspectorBuilderItem]
  let state: InspectorBuilderState

  func performDrop(info: DropInfo) -> Bool {
    state.draggedChildItem = nil
    state.draggedChildParentID = nil
    state.draggedLibraryType = nil
    state.saveToDisk()
    return true
  }

  func dropEntered(info: DropInfo) {
    guard !state.hideChrome else { return }
    
    if let libraryType = state.draggedLibraryType {
      if libraryType != .row && libraryType != .section && libraryType != .subsection {
        state.draggedLibraryType = nil // consume
        withAnimation {
          state.addChildToRow(parentID: parentID, type: libraryType)
        }
      }
    }
  }
}

struct MiniCanvasRowDropDelegate: DropDelegate {
  let child: InspectorBuilderItem
  let parentID: UUID
  let state: InspectorBuilderState

  func performDrop(info: DropInfo) -> Bool {
    state.draggedChildItem = nil
    state.draggedChildParentID = nil
    state.saveToDisk()
    return true
  }

  func dropEntered(info: DropInfo) {
    guard !state.hideChrome else { return }
    
    if let draggedChild = state.draggedChildItem,
       state.draggedChildParentID == parentID,
       draggedChild.id != child.id {
      if let parentIdx = state.items.firstIndex(where: { $0.id == parentID }),
         var children = state.items[parentIdx].children {
        if let fromIndex = children.firstIndex(where: { $0.id == draggedChild.id }),
           let toIndex = children.firstIndex(where: { $0.id == child.id }) {
          withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            children.move(fromOffsets: IndexSet(integer: fromIndex), toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
            state.items[parentIdx].children = children
          }
        }
      }
    }
  }
}
