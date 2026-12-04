public import Graph
public import Ordinal
public import Tagged

extension Machine {

    public struct Builder<Leaf, Failure: Swift::Error, Mode>: ~Copyable {
        @usableFromInline
        var storage: Graph.Sequential<Node<Leaf, Failure, Mode>, Node<Leaf, Failure, Mode>>.Builder

        public var captures: Capture.Store<Mode>

        public let depth: Cardinal?

        @available(*, deprecated, message: "rewrite: depth.map(Int.init(clamping:))")
        @inlinable
        public var maxDepth: Int? {
            depth.map(Int.init(clamping:))
        }

        @inlinable
        public init(depth: Cardinal? = nil) {
            self.storage = .init()
            self.captures = Capture.Store<Mode>()
            self.depth = depth
        }

        @available(*, deprecated, message: "rewrite: Builder.init(depth: $0.map { limit in Cardinal(UInt(clamping: limit)) })")
        @_disfavoredOverload
        @inlinable
        public init<Limit: BinaryInteger>(maxDepth: Limit?) {
            self.init(depth: maxDepth.map { limit in Cardinal(UInt(clamping: limit)) })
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
    public subscript(id: Machine.Node<Leaf, Failure, Mode>.ID) -> Machine.Node<Leaf, Failure, Mode>
    {
        get { storage[id] }
        set { storage[id] = newValue }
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
