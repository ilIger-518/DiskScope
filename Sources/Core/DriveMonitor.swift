import Foundation
import Models

#if canImport(AppKit)
import AppKit
#endif

public final class DriveMonitor {
    private let discoveryService = DriveDiscoveryService()

    public init() {}

    public func currentDrives() -> [DriveInfo] {
        discoveryService.discoverMountedDrives()
    }

    public func driveUpdates() -> AsyncStream<[DriveInfo]> {
        #if canImport(AppKit)
        return AsyncStream { continuation in
            let notificationCenter = NSWorkspace.shared.notificationCenter

            let refresh: @Sendable () -> Void = { [weak self] in
                guard let self else { return }
                continuation.yield(self.currentDrives())
            }

            let mountObserver = notificationCenter.addObserver(
                forName: NSWorkspace.didMountNotification,
                object: nil,
                queue: .main
            ) { _ in
                refresh()
            }

            let unmountObserver = notificationCenter.addObserver(
                forName: NSWorkspace.didUnmountNotification,
                object: nil,
                queue: .main
            ) { _ in
                refresh()
            }

            continuation.yield(self.currentDrives())

            continuation.onTermination = { @Sendable _ in
                notificationCenter.removeObserver(mountObserver)
                notificationCenter.removeObserver(unmountObserver)
            }
        }
        #else
        return AsyncStream { continuation in
            continuation.yield(self.currentDrives())
            continuation.finish()
        }
        #endif
    }
}
