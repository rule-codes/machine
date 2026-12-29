public import Graph
public import Ordinal
public import Storage
public import Tagged

extension Machine {

    public struct Builder<Leaf, Failure: Swift::Error, Mode>: ~Copyable {
        @usableFromInline
        var storage: Graph.Sequential<Node<Leaf, Failure, Mode>, Node<Leaf, Failure, Mode>>.Builder

        public var captures: Capture.Store<Mode>

        public let depth: Cardinal?

        @inlinable
        public init(depth: Cardinal? = nil) {
            self.storage = .init(capacity: .init(clamping: .one))
            self.captures = Capture.Store<Mode>()
            self.depth = depth
        }
    }
}

extension Machine.Builder {

    @inlinable
    public var count: Machine.Node<Leaf, Failure, Mode>.ID.Count {
        storage.count
    }

    @inlinable
    public mutating func allocate(
        _ node: Machine.Node<Leaf, Failure, Mode>
    ) -> Machine.Node<Leaf, Failure, Mode>.ID {
        storage.allocate(node)
    }

    @inlinable
    public subscript(id: Machine.Node<Leaf, Failure, Mode>.ID) -> Machine.Node<Leaf, Failure, Mode>? {
        storage[id]
    }

    @inlinable
    public subscript(unchecked id: Machine.Node<Leaf, Failure, Mode>.ID) -> Machine.Node<Leaf, Failure, Mode> {
        get { storage[unchecked: id] }
        set { storage[unchecked: id] = newValue }
    }

    @inlinable
    public consuming func build() -> Machine.Program<Leaf, Failure, Mode> {
        Machine.Program(
            graph: storage.build(),
            captures: captures.freeze(),
            depth: depth
        )
    }
}

extension Machine.Builder: Swift.Sendable where Leaf: Swift.Sendable, Failure: Swift.Sendable, Mode: Swift.Sendable {}
