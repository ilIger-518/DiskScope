import Foundation
#if canImport(Combine)
import Combine
#endif
import Core
import FileOperations
import Models
import Scanning

public final class AppViewModel: ObservableObject {
    @Published public var selectedDrive: DriveInfo?
    @Published public var searchText: String = ""
    @Published public var minimumSizeFilter: Int64 = 0
    @Published public private(set) var drives: [DriveInfo] = []
    @Published public private(set) var selectedNode: FileNode?
    @Published public private(set) var collector: [FileNode] = []

    public let scanManager: DiskScanManager
    private let driveMonitor: DriveMonitor
    private let deletionManager: FileDeletionManager
    private var driveMonitorTask: Task<Void, Never>?

    public init(
        scanManager: DiskScanManager? = nil,
        driveMonitor: DriveMonitor = DriveMonitor(),
        deletionManager: FileDeletionManager = FileDeletionManager()
    ) {
        self.scanManager = scanManager ?? DiskScanManager()
        self.driveMonitor = driveMonitor
        self.deletionManager = deletionManager
    }

    deinit {
        driveMonitorTask?.cancel()
    }

    public func start() {
        refreshDrives()
        startMonitoringDrives()
    }

    public func refreshDrives() {
        Task {
            let current = driveMonitor.currentDrives()
            await MainActor.run {
                self.updateDrives(current)
            }
        }
    }

    public func startMonitoringDrives() {
        driveMonitorTask?.cancel()
        let updates = driveMonitor.driveUpdates()
        driveMonitorTask = Task { [weak self] in
            guard let self else { return }

            for await current in updates {
                await MainActor.run {
                    self.updateDrives(current)
                }
            }
        }
    }

    private func updateDrives(_ current: [DriveInfo]) {
        drives = current

        if let selectedDrive, current.contains(selectedDrive) {
            return
        }

        selectedDrive = current.first
    }

    public func scanSelectedDrive() {
        guard let drive = selectedDrive else { return }
        scanManager.scan(url: drive.url)
    }

    public var visibleRootNode: FileNode? {
        scanManager.rootNode?.filtered(name: searchText, minimumSize: minimumSizeFilter)
    }

    public func select(node: FileNode?) {
        selectedNode = node
    }

    public func addToCollector(_ node: FileNode) {
        guard !collector.contains(node) else { return }
        collector.append(node)
    }

    public func removeFromCollector(_ node: FileNode) {
        collector.removeAll { $0.id == node.id }
    }

    public func trashCollector() {
        let nodes = collector
        collector.removeAll()
        Task {
            do {
                try await deletionManager.moveToTrash(nodes.map(\.url))
            } catch {
                await MainActor.run {
                    self.collector = nodes
                }
            }
        }
    }
}
