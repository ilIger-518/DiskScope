import Foundation
#if canImport(Combine)
import Combine
#endif
import Models

@MainActor
public final class InspectorViewModel: ObservableObject {
    @Published public private(set) var node: FileNode?

    public init() {}

    public func update(node: FileNode?) {
        self.node = node
    }
}
