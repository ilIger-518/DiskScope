import Foundation
import Models

public actor ScanCache {
    private var nodesByURL: [URL: FileNode] = [:]

    public init() {}

    public func node(for url: URL) -> FileNode? {
        nodesByURL[url]
    }

    public func store(_ node: FileNode) {
        nodesByURL[node.url] = node
    }

    public func clear() {
        nodesByURL.removeAll(keepingCapacity: true)
    }
}
