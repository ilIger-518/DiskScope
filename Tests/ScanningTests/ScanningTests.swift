import Testing
import Foundation
@testable import Models
@testable import Scanning

@Test func scanCacheStoresNodes() async {
    let cache = ScanCache()
    let node = FileNode(url: URL(fileURLWithPath: "/tmp"), name: "tmp", size: 42, isDirectory: false)
    await cache.store(node)
    let cached = await cache.node(for: node.url)
    #expect(cached == node)
}
