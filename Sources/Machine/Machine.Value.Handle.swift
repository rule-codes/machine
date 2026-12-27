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
