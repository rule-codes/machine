import Ordinal
import Tagged

extension Machine.Capture.Store where Mode == Machine.Capture.Mode.Reference {

    @inlinable
    public mutating func insert<Value: Sendable>(_ value: Value) -> Machine.Capture.ID<Value> {
        let raw = Machine.Capture.Slot.ID(slots.count)
        slots.append(Machine.Capture.Slot(value))
        return Machine.Capture.ID<Value>(raw)
    }

}
