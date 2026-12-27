import Ordinal
import Tagged

extension Machine.Next {

    @safe
    public struct Erased<Mode, NodeID>: Sendable {

        public let capture: Machine.Capture.Slot.ID

        @usableFromInline
        let _next:
            @Sendable (
                borrowing Machine.Capture.Frozen<Mode>,
                Machine.Value<Mode>
            ) -> NodeID?
    }
}

extension Machine.Next.Erased {

    @inlinable
    public func next(
        using captures: borrowing Machine.Capture.Frozen<Mode>,
        _ value: Machine.Value<Mode>
    ) -> NodeID? {
        _next(captures, value)
    }
}

extension Machine.Next.Erased where Mode == Machine.Capture.Mode.Reference {

    @inlinable
    public init<In>(
        capture: Machine.Capture.ID<@Sendable (In) -> NodeID>
    ) where NodeID: Sendable {
        let raw = capture.raw
        self.capture = raw
        self._next = { captures, value in
            guard let nextFn = captures.read(raw, as: (@Sendable (In) -> NodeID).self),
                let input = value[as: In.self]
            else { return nil }
            return nextFn(input)
        }
    }
}

extension Machine.Next.Erased where Mode == Machine.Capture.Mode.Unchecked {

    @inlinable
    public init<In>(
        capture: Machine.Capture.ID<(In) -> NodeID>
    ) {
        let raw = capture.raw
        self.capture = raw
        self._next = { captures, value in
            guard let nextFn = captures.read(raw, as: ((In) -> NodeID).self),
                let input = value[as: In.self]
            else { return nil }
            return nextFn(input)
        }
    }
}
