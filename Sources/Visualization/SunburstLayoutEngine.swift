import Foundation
import CoreGraphics
import Models

public struct SunburstLayoutEngine {
    public init() {}

    public func makeSegments(from root: FileNode, baseRingThickness: CGFloat = 78) -> [SunburstSegment] {
        var segments: [SunburstSegment] = []
        walk(node: root, depth: 0, startAngle: .degrees(0), endAngle: .degrees(360), baseRingThickness: baseRingThickness, segments: &segments)
        return segments
    }

    private func walk(
        node: FileNode,
        depth: Int,
        startAngle: DiskScopeAngle,
        endAngle: DiskScopeAngle,
        baseRingThickness: CGFloat,
        segments: inout [SunburstSegment]
    ) {
        let innerRadius = CGFloat(depth) * baseRingThickness
        let outerRadius = innerRadius + baseRingThickness
        segments.append(
            SunburstSegment(
                nodeID: node.id,
                url: node.url,
                depth: depth,
                startAngle: startAngle,
                endAngle: endAngle,
                innerRadius: innerRadius,
                outerRadius: outerRadius,
                color: node.color.opacity(depth == 0 ? 1 : 0.8)
            )
        )

        guard node.isDirectory, !node.children.isEmpty else { return }

        let total = max(1, node.children.reduce(0) { $0 + max(0, $1.size) })
        var cursor = startAngle.degrees

        for child in node.children {
            let fraction = Double(max(0, child.size)) / Double(total)
            let delta = (endAngle.degrees - startAngle.degrees) * fraction
            let childStart = DiskScopeAngle.degrees(cursor)
            let childEnd = DiskScopeAngle.degrees(cursor + delta)
            cursor += delta
            walk(node: child, depth: depth + 1, startAngle: childStart, endAngle: childEnd, baseRingThickness: baseRingThickness, segments: &segments)
        }
    }
}
