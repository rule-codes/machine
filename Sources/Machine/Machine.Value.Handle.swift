public import Ordinal
import Tagged

extension Machine.Value {

    public struct Handle: Hashable, Sendable {

        public let index: Ordinal

        public let generation: UInt32

        @inlinable
        public init(index: Ordinal, generation: UInt32) {
            self.index = index
            self.generation = generation
        }

        @available(*, deprecated, message: "rewrite: Handle.init(index: Ordinal(UInt(clamping: $0)), generation: $1)")
        @_disfavoredOverload
        @inlinable
        public init<Position: BinaryInteger>(index: Position, generation: UInt32) {
            self.init(index: Ordinal(UInt(clamping: index)), generation: generation)
        }
    }
}

extension Machine.Value {

    @usableFromInline
    static func _makeHandle(slot: UInt32, generation: UInt32) -> Handle {
        Handle(index: Ordinal(UInt(slot)), generation: generation)
    }

    @usableFromInline
    static func _slot(_ handle: Handle) -> UInt32 {
        UInt32(handle.index)
    }
}
