import Foundation
import CoreGraphics

public struct SegmentHitTester {
    public init() {}

    public func hitTest(point: CGPoint, center: CGPoint, segments: [SunburstSegment]) -> SunburstSegment? {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let distance = sqrt(dx * dx + dy * dy)
        var angle = atan2(dy, dx)
        if angle < 0 { angle += .pi * 2 }

        return segments.first { segment in
            let start = normalize(segment.startAngle.radians)
            let end = normalize(segment.endAngle.radians)
            let inAngleRange = angle >= start && angle <= end
            let inRadiusRange = distance >= segment.innerRadius && distance <= segment.outerRadius
            return inAngleRange && inRadiusRange
        }
    }

    private func normalize(_ radians: Double) -> Double {
        radians < 0 ? radians + .pi * 2 : radians
    }
}
