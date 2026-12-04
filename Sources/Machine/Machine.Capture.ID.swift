import Ordinal
import Tagged

extension Machine.Capture {

    public struct ID<Value>: Hashable, Sendable {

        public let raw: Slot.ID

        @usableFromInline
        init(_ raw: Slot.ID) {
            self.raw = raw
        }
    }
}
