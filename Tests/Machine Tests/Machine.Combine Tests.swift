import Cardinal
import Graph
import Ordinal
import Tagged
import Testing

@testable import Machine

extension Machine.Capture.Store where Mode == Machine.Capture.Mode.Reference {
    fileprivate mutating func insert<In1: Sendable, In2: Sendable, Out: Sendable>(
        _ fn: @Sendable @escaping (In1, In2) -> Out
    ) -> Machine.Capture.ID<@Sendable (In1, In2) -> Out> {
        func dispatchToBase<V: Sendable>(_ v: V) -> Machine.Capture.ID<V> { self.insert(v) }
        return dispatchToBase(fn)
    }
}

@Suite
struct `Machine.Combine.Erased Tests` {
    typealias Reference = Machine.Capture.Mode.Reference
    typealias Store = Machine.Capture.Store<Reference>
    typealias Value = Machine.Value<Reference>
    typealias Combine = Machine.Combine.Erased<Reference>

    @Test
    func `combine two integers into sum`() {
        var store = Store()
        let captureID = store.insert({ (a: Int, b: Int) in a + b } as @Sendable (Int, Int) -> Int)
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make(10)
        let b = Value.make(20)
        let result = combine.combine(using: frozen, a, b)
        #expect(result?[as: Int.self] == 30)
    }

    @Test
    func `combine different types into tuple`() throws {
        var store = Store()
        let captureID = store.insert(
            { (a: Int, b: String) in (a, b) } as @Sendable (Int, String) -> (Int, String)
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make(42)
        let b = Value.make("hello")
        let result = combine.combine(using: frozen, a, b)

        let tuple = try #require(result?[as: (Int, String).self])
        #expect(tuple.0 == 42)
        #expect(tuple.1 == "hello")
    }

    @Test
    func `combine strings with concatenation`() {
        var store = Store()
        let captureID = store.insert(
            { (a: String, b: String) in a + b } as @Sendable (String, String) -> String
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make("Hello, ")
        let b = Value.make("World!")
        let result = combine.combine(using: frozen, a, b)
        #expect(result?[as: String.self] == "Hello, World!")
    }

    @Test
    func `combine into custom struct`() throws {
        struct Point: Sendable {
            var x: Int
            var y: Int
        }

        var store = Store()
        let captureID = store.insert(
            { (x: Int, y: Int) in Point(x: x, y: y) } as @Sendable (Int, Int) -> Point
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let x = Value.make(10)
        let y = Value.make(20)
        let result = combine.combine(using: frozen, x, y)

        let point = try #require(result?[as: Point.self])
        #expect(point.x == 10)
        #expect(point.y == 20)
    }

    @Test
    func `combine arrays into combined array`() {
        var store = Store()
        let captureID = store.insert(
            { (a: [Int], b: [Int]) in a + b } as @Sendable ([Int], [Int]) -> [Int]
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make([1, 2, 3])
        let b = Value.make([4, 5, 6])
        let result = combine.combine(using: frozen, a, b)
        #expect(result?[as: [Int].self] == [1, 2, 3, 4, 5, 6])
    }

    @Test
    func `combine discarding first value`() {
        var store = Store()
        let captureID = store.insert(
            { (_: Int, b: String) in b } as @Sendable (Int, String) -> String
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make(42)
        let b = Value.make("keep me")
        let result = combine.combine(using: frozen, a, b)
        #expect(result?[as: String.self] == "keep me")
    }

    @Test
    func `combine discarding second value`() {
        var store = Store()
        let captureID = store.insert(
            { (a: String, _: Int) in a } as @Sendable (String, Int) -> String
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make("keep me")
        let b = Value.make(42)
        let result = combine.combine(using: frozen, a, b)
        #expect(result?[as: String.self] == "keep me")
    }

    @Test
    func `combine with closure capture`() {
        let separator = "-"
        var store = Store()
        let captureID = store.insert(
            { (a: String, b: String) in
                a + separator + b
            } as @Sendable (String, String) -> String
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make("left")
        let b = Value.make("right")
        let result = combine.combine(using: frozen, a, b)
        #expect(result?[as: String.self] == "left-right")
    }

    @Test
    func `combine into optional`() {
        var store = Store()
        let captureID = store.insert(
            { (a: Int, b: Int) -> Int? in
                let sum = a + b
                return sum > 0 ? sum : nil
            } as @Sendable (Int, Int) -> Int?
        )
        let combine = Combine(capture: captureID)
        let frozen = store.freeze()

        let a = Value.make(5)
        let b = Value.make(10)
        let result = combine.combine(using: frozen, a, b)
        #expect(result?[as: Int?.self] == 15)
    }

    @Test
    func `values or captures that do not fit give nothing`() {
        var store = Store()
        let count: @Sendable (Int, String) -> Int = { $0 + $1.utf8.count }
        let combine = Machine.Combine.Erased<Reference>(capture: store.insert(count))
        let frozen = store.freeze()
        let empty = Store().freeze()

        #expect(combine.combine(using: frozen, Value.make(1), Value.make("ab"))?[as: Int.self] == 3)
        #expect(combine.combine(using: frozen, Value.make("a"), Value.make("ab")) == nil)
        #expect(combine.combine(using: frozen, Value.make(1), Value.make(2)) == nil)
        #expect(combine.combine(using: empty, Value.make(1), Value.make("ab")) == nil)
    }
}
