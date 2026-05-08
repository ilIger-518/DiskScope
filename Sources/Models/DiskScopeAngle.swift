import Foundation

public struct DiskScopeAngle: Hashable, Sendable {
    public let degrees: Double

    public init(degrees: Double) {
        self.degrees = degrees
    }

    public static func degrees(_ value: Double) -> DiskScopeAngle {
        DiskScopeAngle(degrees: value)
    }

    public var radians: Double {
        degrees * .pi / 180
    }
}

#if canImport(SwiftUI)
import SwiftUI

public extension DiskScopeAngle {
    var swiftUIAngle: SwiftUI.Angle {
        .degrees(degrees)
    }
}
#endif
