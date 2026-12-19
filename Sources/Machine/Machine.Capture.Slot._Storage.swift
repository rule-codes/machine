import Ordinal
public import Ownership
import Tagged

extension Machine.Capture.Slot {

    @usableFromInline
    @safe
    final class _Storage: Sendable {
        @usableFromInline
        let erased: Ownership.Erased.Pointer

        @usableFromInline
        let destroy: @Sendable (UnsafeMutableRawPointer) -> Void

        @usableFromInline
        init(
            payload: UnsafeMutableRawPointer,
            destroy: @escaping @Sendable (UnsafeMutableRawPointer) -> Void
        ) {
            unsafe self.erased = Ownership.Erased.Pointer(payload)
            unsafe self.destroy = destroy
        }

        deinit {
            unsafe destroy(payload)
        }
    }
}

extension Machine.Capture.Slot._Storage {

    @usableFromInline
    var payload: UnsafeMutableRawPointer { unsafe erased.raw }
}
