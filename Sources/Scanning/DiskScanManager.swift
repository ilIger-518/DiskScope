import Foundation
import Core
import Models

public final class DiskScanManager: ObservableObject {
    @Published public private(set) var rootNode: FileNode?
    @Published public private(set) var isScanning = false
    @Published public private(set) var progress = ScanProgress()
    @Published public private(set) var scanError: DiskScopeError?

    private let scanner: FileScanner
    private var activeTask: Task<Void, Never>?

    public init(scanner: FileScanner = FileScanner()) {
        self.scanner = scanner
    }

    public func scan(url: URL) {
        activeTask?.cancel()
        isScanning = true
        scanError = nil
        progress = ScanProgress(rootURL: url)

        activeTask = Task {
            do {
                let node = try await scanner.scan(url: url) { [weak self] update in
                    Task { @MainActor in
                        self?.progress = update
                    }
                }
                await MainActor.run {
                    self.rootNode = node
                    self.progress = ScanProgress(rootURL: url, bytesScanned: self.progress.bytesScanned, filesScanned: self.progress.filesScanned, foldersScanned: self.progress.foldersScanned, currentPath: self.progress.currentPath, isCancelled: false)
                    self.isScanning = false
                }
            } catch is CancellationError {
                await MainActor.run {
                    self.isScanning = false
                    self.progress.isCancelled = true
                }
            } catch {
                await MainActor.run {
                    self.scanError = .unknown(error)
                    self.isScanning = false
                }
            }
        }
    }

    public func cancelScan() {
        activeTask?.cancel()
        isScanning = false
        progress.isCancelled = true
    }
}
