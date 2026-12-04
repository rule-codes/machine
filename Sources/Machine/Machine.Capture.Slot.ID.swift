import Ordinal
import Tagged

extension Machine.Capture.Slot {

    public struct ID: Hashable, Sendable {

        public let rawValue: Int

        @usableFromInline
        init(_ rawValue: Int) {
            self.rawValue = rawValue
        }
    }
}

extension Machine.Capture {

    @available(*, deprecated, renamed: "Machine.Capture.Slot.ID")
    public typealias RawID = Slot.ID
}
