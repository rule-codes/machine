import Ordinal
import Tagged

extension Array {

    @inlinable
    func payloads<Mode, T>(as type: T.Type) -> [T]? where Element == Machine.Value<Mode> {
        guard allSatisfy({ $0.type == ObjectIdentifier(type) }) else { return nil }
        return map { unsafe $0._project(type).pointee }
    }
}
