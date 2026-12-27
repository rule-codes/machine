import Ordinal
import Tagged

extension Machine.Capture {

    public struct Frozen<Mode> {

        @usableFromInline
        let slots: [Slot]

        @usableFromInline
        init(__slots: [Slot]) {
            self.slots = __slots
        }
    }
}

extension Machine.Capture.Frozen {

    @inlinable
    func read<Value>(_ raw: Machine.Capture.Slot.ID, as type: Value.Type) -> Value? {
        slots[raw]?.read(type)
    }
}

extension Machine.Capture.Frozen: Sendable where Mode: Sendable {}
