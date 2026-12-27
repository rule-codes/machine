import Cardinal
import Graph
import Ordinal
import Tagged
import Testing

@testable import Machine

@Suite
struct `Machine.Value.Arena Tests` {
    typealias Reference = Machine.Capture.Mode.Reference
    typealias Value = Machine.Value<Reference>
    typealias Arena = Machine.Value<Reference>.Arena
    typealias Handle = Machine.Value<Reference>.Handle

    @Test
    func `init creates arena with default capacity`() {
        var arena = Arena()
        let value = Value.make(42)
        let handle = arena.allocate(value)
        let read = arena.read(handle)
        #expect(read?[as: Int.self] == 42)
    }

    @Test
    func `init creates arena with custom capacity`() {
        var arena = Arena(capacity: 16)
        let value = Value.make("test")
        let handle = arena.allocate(value)
        let read = arena.read(handle)
        #expect(read?[as: String.self] == "test")
    }

    @Test
    func `allocate returns unique handles`() {
        var arena = Arena()
        let handle1 = arena.allocate(Value.make(1))
        let handle2 = arena.allocate(Value.make(2))
        let handle3 = arena.allocate(Value.make(3))

        #expect(handle1 != handle2)
        #expect(handle2 != handle3)
        #expect(handle1 != handle3)
    }

    @Test
    func `allocate auto-expands capacity`() {
        var arena = Arena(capacity: 2)

        let handles = (0..<10).map { arena.allocate(Value.make($0)) }
        #expect(handles.map { arena.release($0)?[as: Int.self] } == Swift::Array(0..<10))
    }

    @Test
    func `allocate grows an arena created with zero capacity`() {
        var arena = Arena(capacity: 0)
        let first = arena.allocate(Value.make(1))
        let second = arena.allocate(Value.make(2))
        #expect(arena.read(first)?[as: Int.self] == 1)
        #expect(arena.read(second)?[as: Int.self] == 2)
    }

    @Test
    func `read returns correct value`() {
        var arena = Arena()
        let handle = arena.allocate(Value.make(123))
        let value = arena.read(handle)
        #expect(value?[as: Int.self] == 123)
    }

    @Test
    func `read does not remove value`() {
        var arena = Arena()
        let handle = arena.allocate(Value.make(42))

        let value1 = arena.read(handle)
        let value2 = arena.read(handle)

        #expect(value1?[as: Int.self] == 42)
        #expect(value2?[as: Int.self] == 42)
    }

    @Test
    func `release returns and removes value`() {
        var arena = Arena()
        let handle = arena.allocate(Value.make(99))

        let value = arena.release(handle)
        #expect(value?[as: Int.self] == 99)
    }

    @Test
    func `multiple values stored independently`() {
        var arena = Arena()
        let h1 = arena.allocate(Value.make("first"))
        let h2 = arena.allocate(Value.make("second"))
        let h3 = arena.allocate(Value.make("third"))

        #expect(arena.read(h1)?[as: String.self] == "first")
        #expect(arena.read(h2)?[as: String.self] == "second")
        #expect(arena.read(h3)?[as: String.self] == "third")
    }

    @Test
    func `reset clears all values`() {
        var arena = Arena()
        _ = arena.allocate(Value.make(1))
        _ = arena.allocate(Value.make(2))
        _ = arena.allocate(Value.make(3))

        arena.reset()

        let handle = arena.allocate(Value.make(100))
        let value = arena.read(handle)
        #expect(value?[as: Int.self] == 100)
    }

    @Test
    func `handles are equatable`() {
        var arena = Arena()
        let h1 = arena.allocate(Value.make(1))
        let h2 = arena.allocate(Value.make(2))

        #expect(h1 == h1)
        #expect(h1 != h2)
    }

    @Test
    func `handles are hashable`() {
        var arena = Arena()
        let h1 = arena.allocate(Value.make(1))
        let h2 = arena.allocate(Value.make(2))

        var set: Swift::Set<Handle> = []
        set.insert(h1)
        set.insert(h2)

        #expect(set.contains(h1))
        #expect(set.contains(h2))
        #expect(set.count == 2)
    }

    @Test
    func `allocation after partial release`() {
        var arena = Arena()
        let h1 = arena.allocate(Value.make("a"))
        let h2 = arena.allocate(Value.make("b"))

        _ = arena.release(h1)

        #expect(arena.read(h2)?[as: String.self] == "b")

        let h3 = arena.allocate(Value.make("c"))
        #expect(arena.read(h3)?[as: String.self] == "c")
    }

    @Test
    func `handle index is the allocation order`() {
        var arena = Arena(capacity: 4)
        let first = arena.allocate(Value.make(1))
        let second = arena.allocate(Value.make(2))
        #expect(first.index == Ordinal(0))
        #expect(second.index == Ordinal(1))
        #expect(second == Handle(index: 1, generation: 0))
    }

    @Test
    func `a released handle holds no value`() {
        var arena = Arena()
        let handle = arena.allocate(Value.make(1))
        #expect(arena.release(handle)?[as: Int.self] == 1)
        #expect(arena.read(handle) == nil)
        #expect(arena.release(handle) == nil)
    }

    @Test
    func `a handle from before a reset holds no value`() {
        var arena = Arena()
        let old = arena.allocate(Value.make(1))
        arena.reset()
        let new = arena.allocate(Value.make(2))
        #expect(arena.read(old) == nil)
        #expect(arena.release(old) == nil)
        #expect(new == Handle(index: 0, generation: 1))
        #expect(arena.read(new)?[as: Int.self] == 2)
    }

    @Test(arguments: [Ordinal(1), Ordinal(UInt(UInt32.max) + 1), Ordinal(UInt(Int.max) + 1), Ordinal(UInt.max)])
    func `a handle past the last value holds none`(index: Ordinal) {
        var arena = Arena()
        _ = arena.allocate(Value.make(1))
        let handle = Handle(index: index, generation: 0)
        #expect(arena.read(handle) == nil)
        #expect(arena.release(handle) == nil)
    }
}
