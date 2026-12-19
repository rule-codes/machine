import Ordinal
public import Ownership
import Tagged

extension Machine.Value {

    @usableFromInline
    @safe
    final class _Storage: Sendable {
        @usableFromInline
        let erased: Ownership.Erased.Pointer

        @usableFromInline
        let table: _Table

        @usableFromInline
        init(payload: UnsafeMutableRawPointer, table: _Table) {
            unsafe self.erased = Ownership.Erased.Pointer(payload)
            self.table = table
        }

        deinit {
            unsafe table.destroy(payload)
        }
    }
}

extension Machine.Value._Storage {

    @usableFromInline
    var payload: UnsafeMutableRawPointer { unsafe erased.raw }
}
