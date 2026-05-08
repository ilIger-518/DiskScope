import SwiftUI
import Models
import Utilities

public struct InspectorPanelView: View {
    public let node: FileNode?
    public let collector: [FileNode]
    public let onTrashCollector: () -> Void

    public init(node: FileNode?, collector: [FileNode], onTrashCollector: @escaping () -> Void) {
        self.node = node
        self.collector = collector
        self.onTrashCollector = onTrashCollector
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let node {
                Text(node.displayName)
                    .font(.title2.weight(.semibold))
                Text(node.url.path)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                LabeledContent("Size", value: FileSizeFormatter.string(from: node.size))
                LabeledContent("Files", value: "\(node.fileCount)")
                Spacer()
            } else {
                ContentUnavailableView("Nothing selected", systemImage: "cursorarrow.rays")
            }

            if !collector.isEmpty {
                Divider()
                VStack(alignment: .leading, spacing: 8) {
                    Text("Collector")
                        .font(.headline)
                    Text("\(collector.count) item\(collector.count == 1 ? "" : "s") staged for deletion")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Move Collector to Trash", action: onTrashCollector)
                        .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding()
    }
}
