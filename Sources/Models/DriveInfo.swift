import Foundation

public struct DriveInfo: Identifiable, Hashable {
    public let id: String
    public let name: String
    public let url: URL
    public let totalCapacity: Int64
    public let availableCapacity: Int64
    public let usedCapacity: Int64
    public let fileSystemType: String
    public let isRemovable: Bool
    public let isInternal: Bool

    public init(
        id: String,
        name: String,
        url: URL,
        totalCapacity: Int64,
        availableCapacity: Int64,
        usedCapacity: Int64,
        fileSystemType: String,
        isRemovable: Bool,
        isInternal: Bool
    ) {
        self.id = id
        self.name = name
        self.url = url
        self.totalCapacity = totalCapacity
        self.availableCapacity = availableCapacity
        self.usedCapacity = usedCapacity
        self.fileSystemType = fileSystemType
        self.isRemovable = isRemovable
        self.isInternal = isInternal
    }

    public var usedPercentage: Double {
        guard totalCapacity > 0 else { return 0 }
        return Double(usedCapacity) / Double(totalCapacity)
    }
}
