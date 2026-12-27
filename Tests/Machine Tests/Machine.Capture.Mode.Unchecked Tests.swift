import Cardinal
import Graph
import Ordinal
import Tagged
import Testing

@testable import Machine

@Suite
struct `Machine.Capture.Mode.Unchecked Tests` {
    typealias Unchecked = Machine.Capture.Mode.Unchecked
    typealias Value = Machine.Value<Unchecked>

    enum Failure: Swift::Error, Equatable {
        case negative
    }

    typealias Builder = Machine.Builder<Int, Failure, Unchecked>

    final class Counter {
        var count = 0
    }

    @Test
    func `every eraser runs a capture that is not Sendable`() throws {
        let counter = Counter()
        var builder = Builder()

        let increment: (Int) -> Int = {
            counter.count += 1
            return $0 + 1
        }
        let transform = Machine.Transform.Erased<Unchecked>(capture: builder.captures.insert(increment))

        let checked: (Int) throws(Failure) -> Int = { (value: Int) throws(Failure) -> Int in
            counter.count += 1
            guard value >= 0 else { throw .negative }
            return value * 2
        }
        let throwing = Machine.Transform.Throwing<Unchecked, Failure>(capture: builder.captures.insert(checked))

        let add: (Int, Int) -> Int = {
            counter.count += 1
            return $0 + $1
        }
        let combine = Machine.Combine.Erased<Unchecked>(capture: builder.captures.insert(add))

        let leaf = builder.allocate(.leaf(7))
        let choose: (Int) -> Machine.Node<Int, Failure, Unchecked>.ID = { _ in
            counter.count += 1
            return leaf
        }
        let next = Machine.Next.Erased<Unchecked, Machine.Node<Int, Failure, Unchecked>.ID>(capture: builder.captures.insert(choose))

        let finalize = Machine.Finalize.Array<Unchecked>(elementType: Int.self, store: &builder.captures)

        guard case .leaf(let held) = builder[leaf] else {
            Issue.record("Expected a leaf node")
            return
        }
        #expect(held == 7)

        let program = builder.build()
        let frozen = program.captures

        #expect(transform.apply(using: frozen, Value.make(1))?[as: Int.self] == 2)
        #expect(try throwing.apply(using: frozen, Value.make(4))?[as: Int.self] == 8)
        #expect(throws: Failure.negative) { try throwing.apply(using: frozen, Value.make(-1)) }
        #expect(combine.combine(using: frozen, Value.make(2), Value.make(3))?[as: Int.self] == 5)
        #expect(next.next(using: frozen, Value.make(0)) == leaf)
        #expect(finalize.finalize(using: frozen, [Value.make(1), Value.make(2)])?[as: [Int].self] == [1, 2])
        #expect(counter.count == 5)
    }

    @Test
    func `a step gives nothing for a value or captures that do not fit`() throws(Failure) {
        var store = Machine.Capture.Store<Unchecked>()
        let negate: (Int) -> Int = { -$0 }
        let check: (Int) throws(Failure) -> Int = { (value: Int) throws(Failure) -> Int in value }
        let add: (Int, Int) -> Int = { $0 + $1 }
        let count: ([Value]) -> [Int] = { [$0.count] }
        let transform = Machine.Transform.Erased<Unchecked>(capture: store.insert(negate))
        let throwing = Machine.Transform.Throwing<Unchecked, Failure>(capture: store.insert(check))
        let combine = Machine.Combine.Erased<Unchecked>(capture: store.insert(add))
        let next = Machine.Next.Erased<Unchecked, Int>(capture: store.insert(negate))
        let finalize = Machine.Finalize.Array<Unchecked>(elementType: Int.self, store: &store)
        let counting = Machine.Finalize.Array<Unchecked>(capture: store.insert(count))
        let frozen = store.freeze()
        let one = Value.make(1)
        let text = Value.make("1")

        #expect(transform.apply(using: frozen, text) == nil)
        #expect(try throwing.apply(using: frozen, text) == nil)
        #expect(combine.combine(using: frozen, text, one) == nil)
        #expect(combine.combine(using: frozen, one, text) == nil)
        #expect(next.next(using: frozen, text) == nil)
        #expect(finalize.finalize(using: frozen, [one, text]) == nil)
        #expect(counting.finalize(using: frozen, [one, text])?[as: [Int].self] == [2])

        let empty = Machine.Capture.Store<Unchecked>().freeze()
        #expect(transform.apply(using: empty, one) == nil)
        #expect(try throwing.apply(using: empty, one) == nil)
        #expect(combine.combine(using: empty, one, one) == nil)
        #expect(next.next(using: empty, one) == nil)
        #expect(finalize.finalize(using: empty, [one]) == nil)
        #expect(counting.finalize(using: empty, [one]) == nil)
    }
}
