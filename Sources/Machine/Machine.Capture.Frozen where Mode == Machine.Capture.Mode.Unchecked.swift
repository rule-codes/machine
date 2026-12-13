import Ordinal
import Tagged

extension Machine.Capture.Frozen where Mode == Machine.Capture.Mode.Unchecked {

    @inlinable
    public func with<Value, R>(
        _ id: Machine.Capture.ID<Value>,
        _ body: (borrowing Value) -> R
    ) -> R {
        let slot = slots[id.raw]
        let value = slot.read(Value.self)
        return body(value)
    }

    public func with<Value, R, E: Swift::Error>(
        _ raw: Machine.Capture.Slot.ID,
        as _: Value.Type,
        _ body: (borrowing Value) throws(E) -> R
    ) throws(E) -> R {
        let slot = slots[raw]
        let value = slot.read(Value.self)
        return try body(value)
    }
}
