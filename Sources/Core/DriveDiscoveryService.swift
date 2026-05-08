import Foundation
import Models

public struct DriveDiscoveryService {
    public init() {}

    public func discoverMountedDrives() -> [DriveInfo] {
        let keys: [URLResourceKey] = [
            .volumeNameKey,
            .volumeIsInternalKey,
            .volumeIsRemovableKey,
            .volumeTotalCapacityKey,
            .volumeAvailableCapacityKey,
            .volumeLocalizedFormatDescriptionKey
        ]

        let urls = FileManager.default.mountedVolumeURLs(includingResourceValuesForKeys: keys, options: [.skipHiddenVolumes]) ?? []
        return urls.compactMap { url in
            guard let values = try? url.resourceValues(forKeys: Set(keys)) else { return nil }
            let total = Int64(values.volumeTotalCapacity ?? 0)
            let available = Int64(values.volumeAvailableCapacity ?? 0)
            let used = max(0, total - available)
            let name = values.volumeName ?? url.lastPathComponent
            let fileSystemType = values.volumeLocalizedFormatDescription ?? "Unknown"
            let isInternal = values.volumeIsInternal ?? false
            let isRemovable = values.volumeIsRemovable ?? false

            return DriveInfo(
                id: url.path,
                name: name,
                url: url,
                totalCapacity: total,
                availableCapacity: available,
                usedCapacity: used,
                fileSystemType: fileSystemType,
                isRemovable: isRemovable,
                isInternal: isInternal
            )
        }
        .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
