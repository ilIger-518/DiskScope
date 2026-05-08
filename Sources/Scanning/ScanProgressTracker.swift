import Foundation
import Models

public actor ScanProgressTracker {
    private var progress: ScanProgress
    private let handler: @Sendable (ScanProgress) -> Void

    public init(rootURL: URL, handler: @escaping @Sendable (ScanProgress) -> Void) {
        self.progress = ScanProgress(rootURL: rootURL)
        self.handler = handler
        handler(self.progress)
    }

    public func recordFolder(path: String) {
        progress.foldersScanned += 1
        progress.currentPath = path
        handler(progress)
    }

    public func recordFile(bytes: Int64, path: String) {
        progress.filesScanned += 1
        progress.bytesScanned += bytes
        progress.currentPath = path
        handler(progress)
    }

    public func markCancelled() {
        progress.isCancelled = true
        handler(progress)
    }
}