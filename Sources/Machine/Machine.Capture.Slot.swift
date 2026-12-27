import Ordinal
import Tagged

extension Machine.Capture {

    public struct Slot: Sendable {
        @usableFromInline
        let type: ObjectIdentifier

        @usableFromInline
        let storage: _Storage

        @inlinable
        init<T>(_ value: T) {
            let pointer = UnsafeMutablePointer<T>.allocate(capacity: 1)
            unsafe pointer.initialize(to: value)

            self.type = ObjectIdentifier(T.self)
            self.storage = unsafe _Storage(
                payload: UnsafeMutableRawPointer(pointer),
                destroy: { raw in
                    unsafe raw.assumingMemoryBound(to: T.self).deinitialize(count: 1)
                    unsafe raw.deallocate()
                }
            )
        }
    }
}

extension Machine.Capture.Slot {

    @inlinable
    func _project<T>(_: T.Type) -> UnsafePointer<T> {
        unsafe UnsafePointer(storage.payload.assumingMemoryBound(to: T.self))
    }

    @inlinable
    func read<T>(_: T.Type) -> T? {
        guard type == ObjectIdentifier(T.self) else { return nil }
        return unsafe _project(T.self).pointee
    }
}
