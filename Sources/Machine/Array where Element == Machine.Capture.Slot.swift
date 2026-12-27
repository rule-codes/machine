import Ordinal
import Tagged

extension Array where Element == Machine.Capture.Slot {

    @inlinable
    subscript(raw: Machine.Capture.Slot.ID) -> Machine.Capture.Slot? {
        guard raw.index >= 0, raw.index < count else { return nil }
        return self[raw.index]
    }
}
