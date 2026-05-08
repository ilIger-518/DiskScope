import Foundation

public struct ScanProgress: Equatable {
    public var rootURL: URL?
    public var bytesScanned: Int64
    public var filesScanned: Int
    public var foldersScanned: Int
    public var currentPath: String
    public var isCancelled: Bool

    public init(
        rootURL: URL? = nil,
        bytesScanned: Int64 = 0,
        filesScanned: Int = 0,
        foldersScanned: Int = 0,
        currentPath: String = "",
        isCancelled: Bool = false
    ) {
        self.rootURL = rootURL
        self.bytesScanned = bytesScanned
        self.filesScanned = filesScanned
        self.foldersScanned = foldersScanned
        self.currentPath = currentPath
        self.isCancelled = isCancelled
    }
}
