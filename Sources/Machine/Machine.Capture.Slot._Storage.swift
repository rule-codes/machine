import Ordinal
import Tagged

extension Machine.Capture.Slot {

    @usableFromInline
    @safe
    // swift-linter:disable:next unchecked sendable without reason
    // REASON: the pointer and the destroy closure are let; the pointee is written in Slot.init before this class exists and only read after. A slot is reached only through Capture.Store, which is not Sendable, or Capture.Frozen, which is Sendable only in Reference mode, where insert takes only Sendable values.
    final class _Storage: @unchecked Sendable {
        @usableFromInline
        let payload: UnsafeMutableRawPointer

        @usableFromInline
        let destroy: @Sendable (UnsafeMutableRawPointer) -> Void

        @usableFromInline
        init(
            payload: UnsafeMutableRawPointer,
            destroy: @escaping @Sendable (UnsafeMutableRawPointer) -> Void
        ) {
            unsafe (self.payload = payload)
            unsafe (self.destroy = destroy)
        }

        deinit {
            unsafe destroy(payload)
        }
    }
}
