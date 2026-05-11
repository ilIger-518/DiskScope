import Foundation

public struct DiskScopeColor: Hashable, Sendable {
    public enum Base: Hashable, Sendable {
        case accent
        case palette(Int)
    }

    public let base: Base
    public let alpha: Double

    public init(base: Base, alpha: Double = 1) {
        self.base = base
        self.alpha = DiskScopeColor.clamp(alpha)
    }

    public func opacity(_ value: Double) -> DiskScopeColor {
        DiskScopeColor(base: base, alpha: alpha * value)
    }

    public static var accentColor: DiskScopeColor { DiskScopeColor(base: .accent) }

    public static var blue: DiskScopeColor { DiskScopeColor(base: .palette(0)) }
    public static var teal: DiskScopeColor { DiskScopeColor(base: .palette(1)) }
    public static var green: DiskScopeColor { DiskScopeColor(base: .palette(2)) }
    public static var orange: DiskScopeColor { DiskScopeColor(base: .palette(3)) }
    public static var pink: DiskScopeColor { DiskScopeColor(base: .palette(4)) }
    public static var indigo: DiskScopeColor { DiskScopeColor(base: .palette(5)) }
    public static var cyan: DiskScopeColor { DiskScopeColor(base: .palette(6)) }

    private static func clamp(_ value: Double) -> Double {
        max(0, min(1, value))
    }
}

#if canImport(SwiftUI)
import SwiftUI

public extension DiskScopeColor {
    var swiftUIColor: SwiftUI.Color {
        let baseColor: SwiftUI.Color = switch base {
        case .accent:
            .accentColor
        case .palette(let index):
            DiskScopeColor.palette[index.modulo(DiskScopeColor.palette.count)]
        }

        return baseColor.opacity(alpha)
    }

    private static let palette: [SwiftUI.Color] = [.blue, .teal, .green, .orange, .pink, .indigo, .cyan]
}

private extension Int {
    func modulo(_ modulus: Int) -> Int {
        guard modulus > 0 else { return 0 }
        let result = self % modulus
        return result >= 0 ? result : result + modulus
    }
}
#endif
