import Foundation

public extension FileNode {
    func filtered(name query: String, minimumSize: Int64) -> FileNode? {
        let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let matchesQuery = normalizedQuery.isEmpty || displayName.lowercased().contains(normalizedQuery) || url.path.lowercased().contains(normalizedQuery)

        if normalizedQuery.isEmpty, minimumSize <= 0 {
            return self
        }

        if isDirectory {
            let filteredChildren = children.compactMap { $0.filtered(name: query, minimumSize: minimumSize) }
            let matchesSelf = matchesQuery && size >= minimumSize

            if matchesSelf {
                return FileNode(
                    id: id,
                    url: url,
                    name: name,
                    size: size,
                    isDirectory: true,
                    children: filteredChildren.isEmpty ? children : filteredChildren,
                    fileCount: fileCount,
                    color: color
                )
            }

            guard !filteredChildren.isEmpty else { return nil }

            let filteredSize = filteredChildren.reduce(Int64(0)) { $0 + $1.size }
            let filteredFileCount = filteredChildren.reduce(0) { $0 + $1.fileCount }
            return FileNode(
                id: id,
                url: url,
                name: name,
                size: filteredSize,
                isDirectory: true,
                children: filteredChildren,
                fileCount: filteredFileCount,
                color: color
            )
        }

        guard matchesQuery, size >= minimumSize else { return nil }
        return self
    }
}