import Foundation
import Models
import Permissions

public actor FileDeletionManager {
    private let permissionService: PermissionService

    public init(permissionService: PermissionService = PermissionService()) {
        self.permissionService = permissionService
    }

    public func moveToTrash(_ urls: [URL]) async throws {
        for url in urls {
            try Task.checkCancellation()
            _ = permissionService.hasAccess(to: url)
            try FileManager.default.trashItem(at: url, resultingItemURL: nil)
        }
    }

    public func moveNodeToTrash(_ node: FileNode) async throws {
        try await moveToTrash([node.url])
    }
}
