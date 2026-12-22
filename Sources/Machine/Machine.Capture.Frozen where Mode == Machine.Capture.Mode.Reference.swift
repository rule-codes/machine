import Ordinal
import Tagged

extension Machine.Capture.Frozen where Mode == Machine.Capture.Mode.Reference {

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
