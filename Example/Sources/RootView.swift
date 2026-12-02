import SwiftUI
import InspectorKit

enum ShowcaseSection: String, CaseIterable, Identifiable {
  case sectionsRows = "Sections & Rows"
  case textInput = "Text Input"
  case pickerFields = "Picker Fields"
  case numericControls = "Numeric Controls"
  case geometry = "Geometry"
  case actions = "Actions"
  case colorHelpers = "Color Helpers"
  case referenceInspector = "Reference Inspector"
  case inspectorBuilder = "Inspector Builder"

  var id: String { rawValue }

  var icon: String {
    switch self {
    case .sectionsRows: "list.bullet.rectangle"
    case .textInput: "text.cursor"
    case .pickerFields: "square.grid.3x3"
    case .numericControls: "slider.horizontal.3"
    case .geometry: "aspectratio"
    case .actions: "bolt.fill"
    case .colorHelpers: "paintpalette"
    case .referenceInspector: "sidebar.right"
    case .inspectorBuilder: "hammer.fill"
    }
  }
}

struct RootView: View {
  @State private var selection: ShowcaseSection? = .sectionsRows
  @State private var colorScheme: ColorScheme = .light
  @State private var inspectorPresented = true
  @StateObject private var builderState = InspectorBuilderState()
  @Environment(\.design) var ds

  var body: some View {
    NavigationSplitView {
      List(ShowcaseSection.allCases, selection: $selection) { section in
        Label(section.rawValue, systemImage: section.icon).tag(section)
      }
      .navigationTitle("InspectorKit")
    } detail: {
      ContentCanvas(section: selection ?? .sectionsRows)
        .environmentObject(builderState)
        .toolbar {
          ToolbarItem {
            Button {
              colorScheme = colorScheme == .light ? .dark : .light
            } label: {
              Label(
                colorScheme == .light ? "Dark Appearance" : "Light Appearance",
                systemImage: colorScheme == .light ? "moon" : "sun.max")
            }
          }
        }
        .inspector(isPresented: $inspectorPresented) {
          ScrollView {
            categoryView(for: selection ?? .sectionsRows)
              .padding(.horizontal, ds.spacing.margin)
          }
          .environmentObject(builderState)
          .inspectorColumnWidth(min: 280, ideal: 320, max: 420)
        }
    }
    .preferredColorScheme(colorScheme)
    .frame(minWidth: 760, minHeight: 480)
  }

  @ViewBuilder
  private func categoryView(for section: ShowcaseSection) -> some View {
    switch section {
    case .sectionsRows: SectionsRowsView()
    case .textInput: TextInputView()
    case .pickerFields: PickerFieldsView()
    case .numericControls: NumericControlsView()
    case .geometry: GeometryView()
    case .actions: ActionsView()
    case .colorHelpers: ColorHelpersView()
    case .referenceInspector: ReferenceInspectorView()
    case .inspectorBuilder: InspectorBuilderSidebarView()
    }
  }
}

private struct ContentCanvas: View {
  let section: ShowcaseSection

  var body: some View {
    if section == .inspectorBuilder {
      InspectorBuilderCanvasView()
    } else {
      VStack(spacing: 12) {
      Image(systemName: section.icon)
        .font(.system(size: 48))
        .foregroundStyle(.tertiary)
      Text(section.rawValue)
        .font(.title3)
        .foregroundStyle(.secondary)
      Text("InspectorKit's components for this category are shown in the inspector panel on the right, the way a host app would actually present them.")
        .font(.callout)
        .foregroundStyle(.tertiary)
        .multilineTextAlignment(.center)
        .frame(maxWidth: 360)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .navigationTitle(section.rawValue)
    }
  }
}

#Preview {
  RootView()
}
