import Ordinal
import Tagged

extension Machine.Combine {

    @safe
    public struct Erased<Mode>: Sendable {

        public let capture: Machine.Capture.Slot.ID

        @usableFromInline
        let _combine:
            @Sendable (
                borrowing Machine.Capture.Frozen<Mode>,
                Machine.Value<Mode>,
                Machine.Value<Mode>
            ) -> Machine.Value<Mode>?
    }
}

extension Machine.Combine.Erased {

    @inlinable
    public func combine(
        using captures: borrowing Machine.Capture.Frozen<Mode>,
        _ a: Machine.Value<Mode>,
        _ b: Machine.Value<Mode>
    ) -> Machine.Value<Mode>? {
        _combine(captures, a, b)
    }
}

extension Machine.Combine.Erased where Mode == Machine.Capture.Mode.Reference {

    @inlinable
    public init<A, B, Out: Sendable>(
        capture: Machine.Capture.ID<@Sendable (A, B) -> Out>
    ) {
        let raw = capture.raw
        self.capture = raw
        self._combine = { captures, a, b in
            guard let combineFn = captures.read(raw, as: (@Sendable (A, B) -> Out).self) else { return nil }
            return a.combine(b, using: combineFn)
        }
    }
}

extension Machine.Combine.Erased where Mode == Machine.Capture.Mode.Unchecked {

    @inlinable
    public init<A, B, Out>(
        capture: Machine.Capture.ID<(A, B) -> Out>
    ) {
        let raw = capture.raw
        self.capture = raw
        self._combine = { captures, a, b in
            guard let combineFn = captures.read(raw, as: ((A, B) -> Out).self) else { return nil }
            return a.combine(b, using: combineFn)
        }
    }
}
