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
    }
}

extension Machine.Value {

    @usableFromInline
    static func _makeHandle(slot: UInt32, generation: UInt32) -> Handle {
        Handle(index: Ordinal(UInt(slot)), generation: generation)
    }

    @usableFromInline
    static func _slot(_ handle: Handle) -> UInt32 {
        guard let slot = UInt32(exactly: UInt(bitPattern: Int(bitPattern: handle.index))) else {
            preconditionFailure("Machine.Value.Handle: no slot has this index")
        }
        return slot
    }
}
