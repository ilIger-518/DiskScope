import Foundation

public extension URL {
    var diskScopeDisplayName: String {
        lastPathComponent.isEmpty ? path : lastPathComponent
    }

    var diskScopeIsHiddenLike: Bool {
        lastPathComponent.hasPrefix(".")
    }

    func appendingPathComponentSafely(_ component: String) -> URL {
        appendingPathComponent(component, isDirectory: false)
    }
}
