import SwiftUI
import Models
import ViewModels

public struct AppShellView: View {
    @StateObject private var viewModel: AppViewModel
    @State private var hoveredNode: FileNode?

    public init(viewModel: AppViewModel = AppViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        NavigationSplitView {
            SidebarView(
                drives: viewModel.drives,
                selectedDrive: Binding(
                    get: { viewModel.selectedDrive },
                    set: { viewModel.selectedDrive = $0 }
                ),
                onRefresh: viewModel.refreshDrives,
                onScan: viewModel.scanSelectedDrive,
                searchText: Binding(
                    get: { viewModel.searchText },
                    set: { viewModel.searchText = $0 }
                ),
                minimumSizeFilter: Binding(
                    get: { viewModel.minimumSizeFilter },
                    set: { viewModel.minimumSizeFilter = $0 }
                )
            )
        } content: {
            ZStack {
                if let rootNode = viewModel.visibleRootNode {
                    SunburstCanvasView(rootNode: rootNode, onSelectNode: { viewModel.select(node: $0) }, onHoverNode: { hoveredNode = $0 })
                        .padding()
                } else {
                    ContentUnavailableView("Select a drive", systemImage: "externaldrive", description: Text("Scan a mounted disk to inspect usage."))
                }
            }
            .overlay(alignment: .top) {
                if viewModel.scanManager.isScanning {
                    let progress = viewModel.scanManager.progress
                    VStack(alignment: .leading, spacing: 6) {
                        ProgressView(value: Double(progress.filesScanned % 100) / 100.0)
                            .progressViewStyle(.linear)
                        Text(progress.currentPath.isEmpty ? "Scanning…" : progress.currentPath)
                            .font(.caption)
                            .lineLimit(1)
                        Text("\(progress.filesScanned) files, \(progress.foldersScanned) folders")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .padding()
                }
            }
        } detail: {
            InspectorPanelView(
                node: viewModel.selectedNode ?? hoveredNode,
                collector: viewModel.collector,
                onTrashCollector: viewModel.trashCollector
            )
        }
        .task {
            viewModel.start()
        }
    }
}
