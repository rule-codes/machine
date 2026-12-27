public import Graph
public import Ordinal
public import Tagged

extension Machine {

    public struct Program<Leaf, Failure: Swift::Error, Mode> {

        public let graph: Graph.Sequential<Node<Leaf, Failure, Mode>, Node<Leaf, Failure, Mode>>

        public let captures: Machine.Capture.Frozen<Mode>

        public let depth: Cardinal?

        @usableFromInline
        init(
            graph: Graph.Sequential<Node<Leaf, Failure, Mode>, Node<Leaf, Failure, Mode>>,
            captures: Machine.Capture.Frozen<Mode>,
            depth: Cardinal?
        ) {
            self.graph = graph
            self.captures = captures
            self.depth = depth
        }
    }
}

extension Machine.Program: Sendable where Leaf: Sendable, Mode: Sendable {}

extension Machine.Program {

    @inlinable
    public subscript(id: Machine.Node<Leaf, Failure, Mode>.ID) -> Machine.Node<Leaf, Failure, Mode> {
        graph[unchecked: id]
    }
}
