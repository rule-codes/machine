import Ordinal
import Tagged

extension Machine.Capture.Store where Mode == Machine.Capture.Mode.Reference {

    @inlinable
    public mutating func insert<Value: Sendable>(_ value: Value) -> Machine.Capture.ID<Value> {
        let raw = Machine.Capture.Slot.ID(slots.count)
        slots.append(Machine.Capture.Slot(value))
        return Machine.Capture.ID<Value>(raw)
    }

    @inlinable
    public func with<Value: Sendable, R>(
        _ id: Machine.Capture.ID<Value>,
        _ body: (borrowing Value) -> R
    ) -> R {
        let slot = slots[id.raw]
        let value = slot.read(Value.self)
        return body(value)
    }

    @usableFromInline
    func with<Value: Sendable, R, E: Swift::Error>(
        _ raw: Machine.Capture.Slot.ID,
        as _: Value.Type,
        _ body: (borrowing Value) throws(E) -> R
    ) throws(E) -> R {
        let slot = slots[raw]
        let value = slot.read(Value.self)
        return try body(value)
    }
}
