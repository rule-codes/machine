import Ordinal
import Tagged

extension Machine.Capture.Slot {

    public struct ID: Hashable, Sendable {

        public let index: Int

        @usableFromInline
        init(_ index: Int) {
            self.index = index
        }
    }
}
