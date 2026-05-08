import Foundation
import SwiftUI
import Models

public struct SunburstSegment: Identifiable, Hashable {
    public let id: UUID
    public let nodeID: UUID
    public let url: URL
    public let depth: Int
    public let startAngle: Angle
    public let endAngle: Angle
    public let innerRadius: CGFloat
    public let outerRadius: CGFloat
    public let color: Color

    public init(
        id: UUID = UUID(),
        nodeID: UUID,
        url: URL,
        depth: Int,
        startAngle: Angle,
        endAngle: Angle,
        innerRadius: CGFloat,
        outerRadius: CGFloat,
        color: Color
    ) {
        self.id = id
        self.nodeID = nodeID
        self.url = url
        self.depth = depth
        self.startAngle = startAngle
        self.endAngle = endAngle
        self.innerRadius = innerRadius
        self.outerRadius = outerRadius
        self.color = color
    }
}
