import SwiftUI
import Models
import Visualization

public struct SunburstCanvasView: View {
    public let rootNode: FileNode?
    public var onSelectNode: (FileNode) -> Void
    public var onHoverNode: (FileNode?) -> Void

    private let layoutEngine = SunburstLayoutEngine()
    private let hitTester = SegmentHitTester()

    @State private var hoveredSegment: SunburstSegment?

    public init(rootNode: FileNode?, onSelectNode: @escaping (FileNode) -> Void, onHoverNode: @escaping (FileNode?) -> Void) {
        self.rootNode = rootNode
        self.onSelectNode = onSelectNode
        self.onHoverNode = onHoverNode
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let segments = rootNode.map { layoutEngine.makeSegments(from: $0) } ?? []

            Canvas { context, canvasSize in
                let drawCenter = CGPoint(x: canvasSize.width / 2, y: canvasSize.height / 2)

                for segment in segments {
                    var path = Path()
                    path.addArc(center: drawCenter, radius: segment.outerRadius, startAngle: segment.startAngle.swiftUIAngle, endAngle: segment.endAngle.swiftUIAngle, clockwise: false)
                    path.addArc(center: drawCenter, radius: segment.innerRadius, startAngle: segment.endAngle.swiftUIAngle, endAngle: segment.startAngle.swiftUIAngle, clockwise: true)
                    path.closeSubpath()

                    let isHovered = hoveredSegment?.id == segment.id
                    context.fill(path, with: .color(segment.color.opacity(isHovered ? 0.95 : 0.65).swiftUIColor))
                    context.stroke(path, with: .color(.black.opacity(0.08)), lineWidth: 1)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard let hit = hitTester.hitTest(point: value.location, center: center, segments: segments) else {
                            hoveredSegment = nil
                            onHoverNode(nil)
                            return
                        }
                        hoveredSegment = hit
                        onHoverNode(rootNode?.findNode(by: hit.nodeID))
                    }
                    .onEnded { value in
                        guard let hit = hitTester.hitTest(point: value.location, center: center, segments: segments), let node = rootNode?.findNode(by: hit.nodeID) else { return }
                        onSelectNode(node)
                    }
            )
            .animation(.easeInOut(duration: 0.2), value: hoveredSegment?.id)
        }
    }
}

private extension FileNode {
    func findNode(by id: UUID) -> FileNode? {
        if self.id == id { return self }
        for child in children {
            if let match = child.findNode(by: id) {
                return match
            }
        }
        return nil
    }
}
