import Ordinal
import Tagged

extension Array where Element == Machine.Capture.Slot {

    @usableFromInline
    subscript(raw: Machine.Capture.Slot.ID) -> Machine.Capture.Slot {
        self[raw.index]
    }
}
