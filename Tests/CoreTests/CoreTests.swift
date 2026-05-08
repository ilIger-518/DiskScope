import Testing
import Foundation
@testable import Core
@testable import Models

@Test func driveDiscoveryServiceCreatesNoCrashes() {
    let service = DriveDiscoveryService()
    _ = service.discoverMountedDrives()
    #expect(Bool(true))
}

@Test func fileNodeFilteringKeepsMatchingDescendants() {
    let leaf = FileNode(url: URL(fileURLWithPath: "/tmp/Documents/report.pdf"), name: "report.pdf", size: 1024, isDirectory: false)
    let folder = FileNode(url: URL(fileURLWithPath: "/tmp/Documents"), name: "Documents", size: 1024, isDirectory: true, children: [leaf], fileCount: 1)

    let filtered = folder.filtered(name: "report", minimumSize: 0)

    #expect(filtered != nil)
    #expect(filtered?.children.count == 1)
}
