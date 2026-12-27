public import Ordinal
import Tagged

extension Machine.Value {

    public struct Arena: ~Copyable {
        @usableFromInline
        var values: [Machine.Value<Mode>?]

        @usableFromInline
        var generation: UInt32

        @inlinable
        public init(capacity: Cardinal = 64) {
            self.values = []
            self.values.reserveCapacity(Int(clamping: capacity))
            self.generation = 0
        }
    }
}

extension Machine.Value.Arena {

    @inlinable
    public mutating func allocate(
        _ value: consuming Machine.Value<Mode>
    ) -> Machine.Value<Mode>.Handle {
        let index = Ordinal(UInt(bitPattern: values.count))
        values.append(value)
        return Machine.Value<Mode>.Handle(index: index, generation: generation)
    }

    @inlinable
    func slot(_ handle: Machine.Value<Mode>.Handle) -> Int? {
        guard handle.generation == generation,
            let slot = Int(exactly: handle.index),
            slot < values.count
        else { return nil }
        return slot
    }

    @inlinable
    public func read(_ handle: Machine.Value<Mode>.Handle) -> Machine.Value<Mode>? {
        guard let slot = slot(handle) else { return nil }
        return values[slot]
    }

    @inlinable
    public mutating func release(_ handle: Machine.Value<Mode>.Handle) -> Machine.Value<Mode>? {
        guard let slot = slot(handle) else { return nil }
        return values[slot].take()
    }

    @inlinable
    public mutating func reset() {
        values.removeAll(keepingCapacity: true)
        generation &+= 1
    }
}

extension Machine.Value.Arena: Swift.Sendable where Mode: Swift.Sendable {}
