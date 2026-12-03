import Ordinal
import Tagged

extension Machine.Value {

    @usableFromInline
    @safe
    // swift-linter:disable:next unchecked sendable without reason
    // REASON: the pointer and the table are let; the pointee is written in make(_:) before this class exists and only read after. Value is Sendable only when its Mode is, and Reference mode's make(_:) takes only Sendable values.
    final class _Storage: @unchecked Sendable {
        @usableFromInline
        let payload: UnsafeMutableRawPointer

        @usableFromInline
        let table: _Table

        @usableFromInline
        init(payload: UnsafeMutableRawPointer, table: _Table) {
            unsafe (self.payload = payload)
            self.table = table
        }

        deinit {
            unsafe table.destroy(payload)
        }
    }
}
