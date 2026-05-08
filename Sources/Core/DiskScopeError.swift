import Foundation

public enum DiskScopeError: LocalizedError {
    case accessDenied(URL)
    case diskDisconnected(URL)
    case cancelled
    case invalidURL(URL)
    case unknown(Error)

    public var errorDescription: String? {
        switch self {
        case let .accessDenied(url):
            return "Access denied: \(url.path)"
        case let .diskDisconnected(url):
            return "Disk disconnected: \(url.path)"
        case .cancelled:
            return "Operation cancelled"
        case let .invalidURL(url):
            return "Invalid URL: \(url.path)"
        case let .unknown(error):
            return error.localizedDescription
        }
    }
}
