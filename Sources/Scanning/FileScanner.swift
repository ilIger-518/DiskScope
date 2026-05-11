import Foundation
import Models

public actor FileScanner {
    private let cache: ScanCache

    public init(cache: ScanCache = ScanCache()) {
        self.cache = cache
    }

    public func scan(
        url: URL,
        includeHiddenFiles: Bool = false,
        progressHandler: (@Sendable (ScanProgress) -> Void)? = nil
    ) async throws -> FileNode {
        if let cached = await cache.node(for: url) {
            return cached
        }

        let tracker = progressHandler.map { ScanProgressTracker(rootURL: url, handler: $0) }
        let node = try await scanNode(url: url, includeHiddenFiles: includeHiddenFiles, visited: [], tracker: tracker)
        await cache.store(node)
        return node
    }

    private func scanNode(url: URL, includeHiddenFiles: Bool, visited: Set<String>, tracker: ScanProgressTracker?) async throws -> FileNode {
        try Task.checkCancellation()

        let values = try url.resourceValues(forKeys: [
            .isDirectoryKey,
            .isRegularFileKey,
            .isSymbolicLinkKey,
            .isPackageKey,
            .fileSizeKey,
            .nameKey
        ])

        if values.isSymbolicLink == true {
            let node = fileNode(for: url, values: values)
            if let tracker {
                await tracker.recordFile(bytes: node.size, path: node.url.path)
            }
            return node
        }

        let fileID = url.standardizedFileURL.path
        var nextVisited = visited
        guard nextVisited.insert(fileID).inserted else {
            let node = FileNode(url: url, name: values.name ?? url.lastPathComponent, size: 0, isDirectory: true)
            if let tracker {
                await tracker.recordFolder(path: node.url.path)
            }
            return node
        }

        if values.isDirectory == true, values.isPackage != true {
            if let tracker {
                await tracker.recordFolder(path: url.path)
            }
            let children = try await scanChildren(in: url, includeHiddenFiles: includeHiddenFiles, visited: nextVisited, tracker: tracker)
            let totalSize = children.reduce(Int64(0)) { $0 + $1.size }
            let totalFiles = children.reduce(0) { $0 + max(1, $1.fileCount) }
            let directoryName = values.name ?? url.lastPathComponent
            let node = FileNode(
                url: url,
                name: directoryName,
                size: totalSize,
                isDirectory: true,
                children: children,
                fileCount: totalFiles,
                color: color(for: directoryName)
            )
            return node
        }

        let node = fileNode(for: url, values: values)
        if let tracker {
            await tracker.recordFile(bytes: node.size, path: node.url.path)
        }
        return node
    }

    private func scanChildren(in url: URL, includeHiddenFiles: Bool, visited: Set<String>, tracker: ScanProgressTracker?) async throws -> [FileNode] {
        let urls = try FileManager.default.contentsOfDirectory(
            at: url,
            includingPropertiesForKeys: [
                .isDirectoryKey,
                .isPackageKey,
                .isSymbolicLinkKey,
                .fileSizeKey,
                .nameKey
            ],
            options: includeHiddenFiles ? [] : [.skipsHiddenFiles]
        )

        return try await withThrowingTaskGroup(of: FileNode.self) { group in
            for childURL in urls {
                group.addTask {
                    try Task.checkCancellation()
                    return try await self.scanNode(url: childURL, includeHiddenFiles: includeHiddenFiles, visited: visited, tracker: tracker)
                }
            }

            var nodes: [FileNode] = []
            for try await node in group {
                nodes.append(node)
            }
            return nodes.sorted { $0.size > $1.size }
        }
    }

    private func fileNode(for url: URL, values: URLResourceValues) -> FileNode {
        let size = Int64(values.fileSize ?? 0)
        let name = values.name ?? url.lastPathComponent
        return FileNode(
            url: url,
            name: name,
            size: size,
            isDirectory: false,
            children: [],
            fileCount: 1,
            color: color(for: name)
        )
    }

    private func color(for string: String) -> DiskScopeColor {
        let palette: [DiskScopeColor] = [.blue, .teal, .green, .orange, .pink, .indigo, .cyan]
        let hash = UInt(bitPattern: string.hashValue)
        let index = Int(hash % UInt(palette.count))
        return palette[index]
    }
}
