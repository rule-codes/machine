public import Ordinal
import Tagged

extension Machine.Value {

    public struct Arena: ~Copyable {
        @usableFromInline
        var values: [Machine.Value<Mode>?]

        @usableFromInline

        var nextSlot: UInt32

        @usableFromInline
        var generation: UInt32

        @inlinable
        public init(capacity: Cardinal = 64) {
            self.values = [Machine.Value<Mode>?](repeating: nil, count: Int(clamping: capacity))
            self.nextSlot = 0
            self.generation = 0
        }

        @available(*, deprecated, message: "rewrite: Arena.init(capacity: Cardinal(UInt(clamping: $0)))")
        @_disfavoredOverload
        @inlinable
        public init<Count: BinaryInteger>(capacity: Count) {
            self.init(capacity: Cardinal(UInt(clamping: capacity)))
        }
    }
}

extension Machine.Value.Arena {

    @inlinable
    public mutating func allocate(
        _ value: consuming Machine.Value<Mode>
    ) -> Machine.Value<Mode>.Handle {
        let slot = nextSlot
        if Int(slot) >= values.count {
            values.append(contentsOf: repeatElement(nil, count: Swift.max(values.count, 1)))
        }
        values[Int(slot)] = value
        nextSlot += 1
        return Machine.Value._makeHandle(slot: slot, generation: generation)
    }

    @inlinable
    func validateHandle(_ handle: Machine.Value<Mode>.Handle, operation: StaticString) {
        guard handle.generation == generation else {
            // swift-linter:disable:next fatal error outside tests
            // REASON: a stale handle is a broken caller; the README states that using it traps.
            fatalError(
                "Arena.\(operation): stale handle (generation \(handle.generation), current \(generation))"
            )
        }
    }

    @inlinable
    public func read(_ handle: Machine.Value<Mode>.Handle) -> Machine.Value<Mode> {
        validateHandle(handle, operation: "read")
        let slot = Machine.Value<Mode>._slot(handle)
        guard let value = values[Int(slot)] else {
            // swift-linter:disable:next fatal error outside tests
            // REASON: reading a released handle is a broken caller; the README states that it traps.
            fatalError("Arena.read: slot \(slot) is empty")
        }
        return value
    }

    @inlinable
    public mutating func release(_ handle: Machine.Value<Mode>.Handle) -> Machine.Value<Mode> {
        validateHandle(handle, operation: "release")
        let slot = Machine.Value<Mode>._slot(handle)
        guard let value = values[Int(slot)] else {
            // swift-linter:disable:next fatal error outside tests
            // REASON: releasing a handle twice is a broken caller; the README states that it traps.
            fatalError("Arena.release: slot \(slot) is empty")
        }
        values[Int(slot)] = nil
        return value
    }

    @inlinable
    public mutating func reset() {
        for element in 0..<Int(nextSlot) { values[element] = nil }
        nextSlot = 0
        generation &+= 1
    }
}
