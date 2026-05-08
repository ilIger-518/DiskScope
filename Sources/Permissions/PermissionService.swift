import Foundation

public struct PermissionService {
    public init() {}

    public func hasAccess(to url: URL) -> Bool {
        do {
            return try url.checkResourceIsReachable()
        } catch {
            return false
        }
    }

    public func makeBookmark(for url: URL) throws -> Data {
        try url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
    }

    public func resolveBookmark(_ data: Data) throws -> URL {
        var isStale = false
        return try URL(resolvingBookmarkData: data, options: [.withSecurityScope], relativeTo: nil, bookmarkDataIsStale: &isStale)
    }
}
