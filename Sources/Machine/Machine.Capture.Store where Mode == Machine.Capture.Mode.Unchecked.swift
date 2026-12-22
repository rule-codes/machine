import Ordinal
import Tagged

extension Machine.Capture.Store where Mode == Machine.Capture.Mode.Unchecked {

    @inlinable
    public mutating func insert<Value>(_ value: Value) -> Machine.Capture.ID<Value> {
        let raw = Machine.Capture.Slot.ID(slots.count)
        slots.append(Machine.Capture.Slot(value))
        return Machine.Capture.ID<Value>(raw)
    }

}
