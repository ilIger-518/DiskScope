import Testing
import Foundation
@testable import Models
@testable import Visualization

@Test func layoutEngineCreatesSegments() {
    let child = FileNode(url: URL(fileURLWithPath: "/tmp/child"), name: "child", size: 10, isDirectory: false)
    let root = FileNode(url: URL(fileURLWithPath: "/tmp"), name: "root", size: 10, isDirectory: true, children: [child], fileCount: 1)
    let segments = SunburstLayoutEngine().makeSegments(from: root)
    #expect(!segments.isEmpty)
}
