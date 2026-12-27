import Ordinal
import Tagged

extension Machine {

    @safe
    public struct Value<Mode> {
        @usableFromInline
        let type: ObjectIdentifier

        @usableFromInline
        let storage: _Storage

        @usableFromInline
        init(type: ObjectIdentifier, storage: _Storage) {
            self.type = type
            self.storage = storage
        }
    }
}

extension Machine.Value {

    @inlinable
    func _project<T: ~Copyable>(_: T.Type) -> UnsafePointer<T> {
        unsafe UnsafePointer(storage.payload.assumingMemoryBound(to: T.self))
    }
}

extension Machine.Value {

    @inlinable
    public subscript<T>(as type: T.Type) -> T? {
        guard self.type == ObjectIdentifier(T.self) else { return nil }
        return unsafe _project(type).pointee
    }

    @inlinable
    public func read<T: ~Copyable, Result, Failure: Swift::Error>(
        as type: T.Type,
        _ body: (borrowing T) throws(Failure) -> Result
    ) throws(Failure) -> Result? {
        guard self.type == ObjectIdentifier(T.self) else { return nil }
        return try unsafe body(_project(type).pointee)
    }
}

extension Machine.Value where Mode == Machine.Capture.Mode.Reference {

    @inlinable
    func apply<In, Out: Sendable>(_ transform: (In) -> Out) -> Machine.Value<Mode>? {
        guard let input = self[as: In.self] else { return nil }
        return .make(transform(input))
    }

    @inlinable
    func apply<In, Out: Sendable, E: Swift::Error>(
        _ transform: (In) throws(E) -> Out
    ) throws(E) -> Machine.Value<Mode>? {
        guard let input = self[as: In.self] else { return nil }
        return .make(try transform(input))
    }

    @inlinable
    func combine<A, B, Out: Sendable>(
        _ other: Machine.Value<Mode>,
        using combineFn: (A, B) -> Out
    ) -> Machine.Value<Mode>? {
        guard let a = self[as: A.self], let b = other[as: B.self] else { return nil }
        return .make(combineFn(a, b))
    }
}

extension Machine.Value where Mode == Machine.Capture.Mode.Unchecked {

    @inlinable
    func apply<In, Out>(_ transform: (In) -> Out) -> Machine.Value<Mode>? {
        guard let input = self[as: In.self] else { return nil }
        return .make(transform(input))
    }

    @inlinable
    func apply<In, Out, E: Swift::Error>(
        _ transform: (In) throws(E) -> Out
    ) throws(E) -> Machine.Value<Mode>? {
        guard let input = self[as: In.self] else { return nil }
        return .make(try transform(input))
    }

    @inlinable
    func combine<A, B, Out>(
        _ other: Machine.Value<Mode>,
        using combineFn: (A, B) -> Out
    ) -> Machine.Value<Mode>? {
        guard let a = self[as: A.self], let b = other[as: B.self] else { return nil }
        return .make(combineFn(a, b))
    }
}

extension Machine.Value where Mode == Machine.Capture.Mode.Reference {

    @inlinable
    public static func make<T: Sendable & ~Copyable>(_ value: consuming T) -> Machine.Value<Mode> {
        let payload = UnsafeMutablePointer<T>.allocate(capacity: 1)
        unsafe payload.initialize(to: value)

        let table = _Table(T.self)
        let storage = unsafe _Storage(
            payload: UnsafeMutableRawPointer(payload),
            table: table
        )

        return Machine.Value<Mode>(
            type: ObjectIdentifier(T.self),
            storage: storage
        )
    }
}

extension Machine.Value where Mode == Machine.Capture.Mode.Unchecked {

    @inlinable
    public static func make<T: ~Copyable>(_ value: consuming T) -> Machine.Value<Mode> {
        let payload = UnsafeMutablePointer<T>.allocate(capacity: 1)
        unsafe payload.initialize(to: value)

        let table = _Table(T.self)
        let storage = unsafe _Storage(
            payload: UnsafeMutableRawPointer(payload),
            table: table
        )

        return Machine.Value<Mode>(
            type: ObjectIdentifier(T.self),
            storage: storage
        )
    }
}

extension Machine.Value: Sendable where Mode: Sendable {}
