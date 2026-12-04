import Ordinal
import Tagged

extension Array where Element == Machine.Capture.Slot {

    @usableFromInline
    subscript(raw: Machine.Capture.Slot.ID) -> Machine.Capture.Slot {
        // swift-linter:disable:next raw value access
        // REASON: the capture's ID is its insertion index in this array; this subscript is the one place an ID becomes an index.
        self[raw.rawValue]
    }
}
