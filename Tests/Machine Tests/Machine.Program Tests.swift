import Cardinal
import Graph
import Ordinal
import Standard_Library_Extensions_Test_Support
import Tagged
import Testing

@testable import Machine

extension Machine.Capture.Store where Mode == Machine.Capture.Mode.Reference {
    fileprivate mutating func insert<In: Sendable, Out: Sendable>(
        _ fn: @Sendable @escaping (In) -> Out
    ) -> Machine.Capture.ID<@Sendable (In) -> Out> {
        func dispatchToBase<V: Sendable>(_ v: V) -> Machine.Capture.ID<V> { self.insert(v) }
        return dispatchToBase(fn)
    }

    fileprivate mutating func insert<In1: Sendable, In2: Sendable, Out: Sendable>(
        _ fn: @Sendable @escaping (In1, In2) -> Out
    ) -> Machine.Capture.ID<@Sendable (In1, In2) -> Out> {
        func dispatchToBase<V: Sendable>(_ v: V) -> Machine.Capture.ID<V> { self.insert(v) }
        return dispatchToBase(fn)
    }
}

@Suite
struct `Machine.Program Tests` {
    typealias Reference = Machine.Capture.Mode.Reference
    typealias Store = Machine.Capture.Store<Reference>
    typealias Value = Machine.Value<Reference>

    enum Leaf: Equatable, Sendable {
        case readByte
        case readInt
    }

    enum Failure: Swift::Error, Sendable {
        case failed
    }

    typealias TestNode = Machine.Node<Leaf, Failure, Reference>
    typealias TestBuilder = Machine.Builder<Leaf, Failure, Reference>
    typealias TestProgram = Machine.Program<Leaf, Failure, Reference>

    @Test
    func `builder creates empty program`() {
        let builder = TestBuilder()
        let program = builder.build()
        #expect(program.graph.isEmpty)
    }

    @Test
    func `builder stores depth`() {
        let builder = TestBuilder(depth: 100)
        let program = builder.build()
        #expect(program.depth == 100)
    }

    @Test
    func `builder with nil depth`() {
        let builder = TestBuilder(depth: .none)
        let program = builder.build()
        #expect(program.depth == nil)
    }

    @Test
    func `allocate returns unique IDs`() {
        var builder = TestBuilder()
        let id0 = builder.allocate(TestNode.hole)
        let id1 = builder.allocate(TestNode.hole)
        let id2 = builder.allocate(TestNode.hole)

        #expect(id0 != id1)
        #expect(id1 != id2)
        #expect(id0 != id2)
    }

    @Test
    func `allocate stores node`() {
        var builder = TestBuilder()
        let id = builder.allocate(TestNode.leaf(.readByte))
        let program = builder.build()

        if case .leaf(let leaf) = program[id] {
            #expect(leaf == .readByte)
        } else {
            Issue.record("Expected leaf node")
        }
    }

    @Test
    func `subscript get retrieves correct node`() {
        var builder = TestBuilder()
        let id1 = builder.allocate(TestNode.pure(Value.make(42)))
        let id2 = builder.allocate(TestNode.leaf(.readInt))
        let program = builder.build()

        if case .pure(let value) = program[id1] {
            #expect(value[as: Int.self] == 42)
        } else {
            Issue.record("Expected pure node at id1")
        }

        if case .leaf(let leaf) = program[id2] {
            #expect(leaf == .readInt)
        } else {
            Issue.record("Expected leaf node at id2")
        }
    }

    @Test
    func `builder subscript patches hole`() {
        var builder = TestBuilder()
        let id = builder.allocate(TestNode.hole)

        builder[unchecked: id] = .leaf(.readByte)
        let program = builder.build()

        if case .leaf(let leaf) = program[id] {
            #expect(leaf == .readByte)
        } else {
            Issue.record("Expected leaf node after modification")
        }
    }

    @Test
    func `count grows with allocations`() {
        var builder = TestBuilder()
        let c0 = builder.count

        _ = builder.allocate(TestNode.hole)
        let c1 = builder.count
        #expect(c1 > c0)

        _ = builder.allocate(TestNode.hole)
        let c2 = builder.count
        #expect(c2 > c1)

        _ = builder.allocate(TestNode.hole)
        let c3 = builder.count
        #expect(c3 > c2)
    }

    @Test
    func `program with various node types`() {
        var builder = TestBuilder()

        let pureId = builder.allocate(TestNode.pure(Value.make("test")))
        let leafId = builder.allocate(TestNode.leaf(.readByte))
        let holeId = builder.allocate(TestNode.hole)

        let captureID = builder.captures.insert({ (x: Int) in x * 2 } as @Sendable (Int) -> Int)
        let transform = Machine.Transform.Erased<Reference>(capture: captureID)
        let mapId = builder.allocate(TestNode.map(child: pureId, transform: transform))

        let program = builder.build()

        #expect(!program.graph.isEmpty)

        if case .pure = program[pureId] {
        } else {
            Issue.record("Expected pure at pureId")
        }

        if case .leaf = program[leafId] {
        } else {
            Issue.record("Expected leaf at leafId")
        }

        if case .hole = program[holeId] {
        } else {
            Issue.record("Expected hole at holeId")
        }

        if case .map(let child, _) = program[mapId] {
            #expect(child == pureId)
        } else {
            Issue.record("Expected map at mapId")
        }
    }

    @Test
    func `forward reference pattern`() {
        var builder = TestBuilder()

        let recursiveId = builder.allocate(TestNode.hole)

        let bodyId = builder.allocate(TestNode.ref(recursiveId))

        builder[unchecked: recursiveId] = .leaf(.readByte)

        let program = builder.build()

        if case .ref(let target) = program[bodyId] {
            #expect(target == recursiveId)
        } else {
            Issue.record("Expected ref at bodyId")
        }

        if case .leaf = program[recursiveId] {
        } else {
            Issue.record("Expected leaf at recursiveId after fill")
        }
    }

    @Test
    func `oneOf with multiple alternatives`() {
        var builder = TestBuilder()

        let alt1 = builder.allocate(TestNode.leaf(.readByte))
        let alt2 = builder.allocate(TestNode.leaf(.readInt))
        let alt3 = builder.allocate(TestNode.pure(Value.make(0)))

        let oneOfId = builder.allocate(TestNode.oneOf([alt1, alt2, alt3]))

        let program = builder.build()

        if case .oneOf(let alternatives) = program[oneOfId] {
            #expect(alternatives.count == 3)
            #expect(alternatives[0] == alt1)
            #expect(alternatives[1] == alt2)
            #expect(alternatives[2] == alt3)
        } else {
            Issue.record("Expected oneOf node")
        }
    }

    @Test
    func `sequence node stores both children`() {
        var builder = TestBuilder()

        let first = builder.allocate(TestNode.leaf(.readByte))
        let second = builder.allocate(TestNode.leaf(.readInt))
        let captureID = builder.captures.insert(
            { (a: Int, b: Int) in (a, b) } as @Sendable (Int, Int) -> (Int, Int)
        )
        let combine = Machine.Combine.Erased<Reference>(capture: captureID)

        let seqId = builder.allocate(TestNode.sequence(a: first, b: second, combine: combine))

        let program = builder.build()

        if case .sequence(let a, let b, _) = program[seqId] {
            #expect(a == first)
            #expect(b == second)
        } else {
            Issue.record("Expected sequence node")
        }
    }

    @Test
    func `many node configuration`() {
        var builder = TestBuilder()

        let child = builder.allocate(TestNode.leaf(.readByte))
        let finalize = Machine.Finalize.Array<Reference>(elementType: Int.self, store: &builder.captures)

        let manyId = builder.allocate(TestNode.many(child: child, finalize: finalize))

        let program = builder.build()

        if case .many(let childId, _) = program[manyId] {
            #expect(childId == child)
        } else {
            Issue.record("Expected many node")
        }
    }

    @Test
    func `optional node configuration`() {
        var builder = TestBuilder()

        let child = builder.allocate(TestNode.leaf(.readByte))
        let captureID = builder.captures.insert(
            { (x: Int) in x as Int? } as @Sendable (Int) -> Int?
        )
        let wrapSome = Machine.Transform.Erased<Reference>(capture: captureID)
        let noneValue = Value.make(Int?(nil))

        let optId = builder.allocate(
            TestNode.optional(child: child, wrapSome: wrapSome, noneValue: noneValue)
        )

        let program = builder.build()

        if case .optional(let childId, _, let none) = program[optId] {
            #expect(childId == child)
            #expect(none[as: Int?.self] == .some(nil))
        } else {
            Issue.record("Expected optional node")
        }
    }

    @Test
    func `transform throwing applies the capture`() throws(Failure) {
        var builder = TestBuilder()
        let double: @Sendable (Int) throws(Failure) -> Int = { (x: Int) throws(Failure) -> Int in
            guard x >= 0 else { throw .failed }
            return x * 2
        }
        let transform = Machine.Transform.Throwing<Reference, Failure>(capture: builder.captures.insert(double))
        let program = builder.build()

        #expect(try transform.apply(using: program.captures, Value.make(21))?[as: Int.self] == 42)
        #expect(throws: Failure.failed) { try transform.apply(using: program.captures, Value.make(-1)) }
    }

    @Test
    func `a node past the last one is absent`() {
        var builder = TestBuilder()
        let id = builder.allocate(.leaf(.readByte))
        let past = TestNode.ID(1)
        guard case .leaf = builder[id], case .leaf = builder[unchecked: id] else {
            Issue.record("Expected a leaf node")
            return
        }
        #expect(builder[past] == nil)
        let program = builder.build()
        #expect(program[past] == nil)
    }
}

#if os(macOS) || os(Linux) || os(Windows)
    extension `Machine.Program Tests` {

        @Test(.hang)
        func `an unchecked read of a builder stops past its last node`() async {
            await #expect(processExitsWith: .failure) {
                var builder = Machine.Builder<Int, Never, Reference>()
                _ = builder.allocate(.leaf(1))
                _ = builder[unchecked: 1]
            }
        }

        @Test(.hang)
        func `an unchecked write to a builder stops past its last node`() async {
            await #expect(processExitsWith: .failure) {
                var builder = Machine.Builder<Int, Never, Reference>()
                _ = builder.allocate(.leaf(1))
                builder[unchecked: 1] = .hole
            }
        }
    }
#endif
