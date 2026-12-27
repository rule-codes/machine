import Ordinal
import Tagged

extension Machine.Finalize {

    @safe
    public struct Array<Mode>: Sendable {

        public let capture: Machine.Capture.Slot.ID

        @usableFromInline
        let _finalize:
            @Sendable (
                borrowing Machine.Capture.Frozen<Mode>,
                [Machine.Value<Mode>]
            ) -> Machine.Value<Mode>?
    }
}

extension Machine.Finalize.Array {

    @inlinable
    public func finalize(
        using captures: borrowing Machine.Capture.Frozen<Mode>,
        _ values: [Machine.Value<Mode>]
    ) -> Machine.Value<Mode>? {
        _finalize(captures, values)
    }
}

extension Machine.Finalize.Array where Mode == Machine.Capture.Mode.Reference {

    @inlinable
    public init<T: Sendable>(
        capture: Machine.Capture.ID<@Sendable ([Machine.Value<Mode>]) -> [T]>
    ) {
        let raw = capture.raw
        self.capture = raw
        self._finalize = { captures, values in
            guard let finalizeFn = captures.read(raw, as: (@Sendable ([Machine.Value<Mode>]) -> [T]).self) else { return nil }
            return .make(finalizeFn(values))
        }
    }

    @inlinable
    public init<T: Sendable>(
        elementType: T.Type,
        store: inout Machine.Capture.Store<Mode>
    ) {
        let finalizeFn: @Sendable ([Machine.Value<Mode>]) -> [T]? = { $0.payloads(as: T.self) }
        let raw = store.insert(finalizeFn).raw
        self.capture = raw
        self._finalize = { captures, values in
            guard let finalizeFn = captures.read(raw, as: (@Sendable ([Machine.Value<Mode>]) -> [T]?).self),
                let elements = finalizeFn(values)
            else { return nil }
            return .make(elements)
        }
    }
}

extension Machine.Finalize.Array where Mode == Machine.Capture.Mode.Unchecked {

    @inlinable
    public init<T>(
        capture: Machine.Capture.ID<([Machine.Value<Mode>]) -> [T]>
    ) {
        let raw = capture.raw
        self.capture = raw
        self._finalize = { captures, values in
            guard let finalizeFn = captures.read(raw, as: (([Machine.Value<Mode>]) -> [T]).self) else { return nil }
            return .make(finalizeFn(values))
        }
    }

    @inlinable
    public init<T>(
        elementType: T.Type,
        store: inout Machine.Capture.Store<Mode>
    ) {
        let finalizeFn: ([Machine.Value<Mode>]) -> [T]? = { $0.payloads(as: T.self) }
        let raw = store.insert(finalizeFn).raw
        self.capture = raw
        self._finalize = { captures, values in
            guard let finalizeFn = captures.read(raw, as: (([Machine.Value<Mode>]) -> [T]?).self),
                let elements = finalizeFn(values)
            else { return nil }
            return .make(elements)
        }
    }
}
