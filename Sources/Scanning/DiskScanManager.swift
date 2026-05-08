import Foundation
import Core
import Models

#if canImport(Combine)
import Combine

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
        rootNode = nil

        activeTask = Task {
            do {
                let node = try await scanner.scan(url: url) { [weak self] update in
                    Task { @MainActor in
                        if let self = self {
                            self.progress = update
                        }
                    }
                }
                await MainActor.run {
                    self.rootNode = node
                    self.isScanning = false
                }
            } catch is CancellationError {
                await MainActor.run {
                    self.isScanning = false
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
#else
public final class DiskScanManager {
    public private(set) var rootNode: FileNode?
    public private(set) var isScanning = false
    public private(set) var progress = ScanProgress()
    public private(set) var scanError: DiskScopeError?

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
        rootNode = nil

        activeTask = Task {
            do {
                let node = try await scanner.scan(url: url) { [weak self] update in
                    Task { @MainActor in
                        self?.progress = update
                    }
                }
                await MainActor.run {
                    self.rootNode = node
                    self.isScanning = false
                }
            } catch is CancellationError {
                await MainActor.run {
                    self.isScanning = false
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
#endif
