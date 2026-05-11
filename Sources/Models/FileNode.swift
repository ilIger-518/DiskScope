import Foundation

public struct FileNode: Identifiable, Hashable {
    public let id: UUID
    public let url: URL
    public let name: String
    public let size: Int64
    public let isDirectory: Bool
    public let children: [FileNode]
    public let fileCount: Int
    public let color: DiskScopeColor

    public init(
        id: UUID = UUID(),
        url: URL,
        name: String,
        size: Int64,
        isDirectory: Bool,
        children: [FileNode] = [],
        fileCount: Int = 0,
        color: DiskScopeColor = .accentColor
    ) {
        self.id = id
        self.url = url
        self.name = name
        self.size = size
        self.isDirectory = isDirectory
        self.children = children
        self.fileCount = fileCount
        self.color = color
    }

    public var displayName: String {
        name.isEmpty ? url.lastPathComponent : name
    }
}
