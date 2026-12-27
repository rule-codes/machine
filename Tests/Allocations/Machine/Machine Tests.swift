#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Machine
    import Testing

    // CEILING: these calls build the storage they return or keep: the builder's graph and capture store,
    //   the arena's slots, a value's payload and type table, a capture's slot, and the closure that a
    //   finalizer holds. An erased step holds its closure; a call of one reads the closure out of its slot
    //   in a new context and returns a new value; a builder grows its node storage.
    extension Allocations {
        @Test
        func `Machine.Builder.init(depth:) makes its storage`() {
            Self.record("Machine.Builder.init(depth:)", expected: 2) {
                Benchmark.consume(Machine.Builder<Int, CancellationError, Int>())
            }
        }

        @Test
        func `Machine.Capture.Store.insert(_:) keeps the value in a slot in mode Reference`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            Self.record(
                "Machine.Capture.Store.insert(_: Value) where Mode == Machine.Capture.Mode.Reference, Value: Sendable",
                expected: 3
            ) {
                Benchmark.consume(store.insert(1) as Machine.Capture.ID<Int>)
            }
        }

        @Test
        func `Machine.Capture.Store.insert(_:) keeps the value in a slot in mode Unchecked`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Unchecked>()
            Self.record(
                "Machine.Capture.Store.insert(_: Value) where Mode == Machine.Capture.Mode.Unchecked",
                expected: 3
            ) {
                Benchmark.consume(store.insert(1) as Machine.Capture.ID<Int>)
            }
        }

        @Test
        func `Machine.Finalize.Array.init(elementType:store:) keeps its closure in mode Reference`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            Self.record(
                "Machine.Finalize.Array.init(elementType: T.Type, store: inout Machine.Capture.Store<Mode>) where Mode == Machine.Capture.Mode.Reference, T: Sendable",
                expected: 4
            ) {
                Benchmark.consume(Machine.Finalize.Array<Machine.Capture.Mode.Reference>(elementType: Int.self, store: &store))
            }
        }

        @Test
        func `Machine.Finalize.Array.init(elementType:store:) keeps its closure in mode Unchecked`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Unchecked>()
            Self.record(
                "Machine.Finalize.Array.init(elementType: T.Type, store: inout Machine.Capture.Store<Mode>) where Mode == Machine.Capture.Mode.Unchecked",
                expected: 4
            ) {
                Benchmark.consume(Machine.Finalize.Array<Machine.Capture.Mode.Unchecked>(elementType: Int.self, store: &store))
            }
        }

        @Test
        func `Machine.Value.Arena.init(capacity:) makes its slots`() {
            Self.record("Machine.Value.Arena.init(capacity:)", expected: 1) {
                Benchmark.consume(Machine.Value<Machine.Capture.Mode.Reference>.Arena())
            }
        }

        @Test
        func `Machine.Value.make(_:) keeps its payload in mode Reference`() {
            Self.record(
                "Machine.Value.make(_: T) where Mode == Machine.Capture.Mode.Reference, T: Sendable",
                expected: 2
            ) {
                Benchmark.consume(Machine.Value<Machine.Capture.Mode.Reference>.make(1))
            }
        }

        @Test
        func `Machine.Value.make(_:) keeps its payload in mode Unchecked`() {
            Self.record(
                "Machine.Value.make(_: T) where Mode == Machine.Capture.Mode.Unchecked",
                expected: 2
            ) {
                Benchmark.consume(Machine.Value<Machine.Capture.Mode.Unchecked>.make(1))
            }
        }

        @Test
        func `Machine.Value.Arena.read(_:) finds the value`() {
            var arena = Machine.Value<Machine.Capture.Mode.Reference>.Arena()
            let handle = arena.allocate(Machine.Value<Machine.Capture.Mode.Reference>.make(1))
            Self.record("Machine.Value.Arena.read(_:)", expected: 0) {
                Benchmark.consume(arena.read(handle))
            }
        }

        @Test
        func `Machine.Value.Arena.allocate(_:) fills a slot`() {
            var arena = Machine.Value<Machine.Capture.Mode.Reference>.Arena()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Value.Arena.allocate(_:)", expected: 0) {
                Benchmark.consume(arena.allocate(value))
            }
        }

        @Test
        func `Machine.Value.Arena.release(_:) empties a slot`() {
            var arena = Machine.Value<Machine.Capture.Mode.Reference>.Arena()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Value.Arena.release(_:)", expected: 0) {
                Benchmark.consume(arena.release(arena.allocate(value)))
            }
        }

        @Test
        func `Machine.Value.Arena.reset() empties the slots`() {
            var arena = Machine.Value<Machine.Capture.Mode.Reference>.Arena()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Value.Arena.reset()", expected: 0) {
                _ = arena.allocate(value)
                arena.reset()
            }
        }

        @Test
        func `Machine.Value.subscript(as:) reads the payload`() {
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Value.subscript(as:)", expected: 0) {
                Benchmark.consume(value[as: Int.self])
            }
        }

        @Test
        func `Machine.Value.read(as:_:) borrows the payload`() {
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Value.read(as:_:)", expected: 0) {
                Benchmark.consume(value.read(as: Int.self) { $0 })
            }
        }

        @Test
        func `Machine.Builder.allocate(_:) stores a node`() {
            var builder = Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>()
            Self.record("Machine.Builder.allocate(_:)", expected: 1) {
                Benchmark.consume(builder.allocate(.hole))
            }
        }

        @Test
        func `Machine.Builder.subscript(_:) reads a node`() {
            var builder = Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>()
            let id = builder.allocate(.hole)
            Self.record("Machine.Builder.subscript(_:)", expected: 0) {
                Benchmark.consume(builder[id])
            }
        }

        @Test
        func `Machine.Builder.subscript(unchecked:) reads a node`() {
            var builder = Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>()
            let id = builder.allocate(.hole)
            Self.record("Machine.Builder.subscript(unchecked:)", expected: 0) {
                Benchmark.consume(builder[unchecked: id])
            }
        }

        @Test
        func `Machine.Builder.build() freezes the program`() {
            var first: Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>? = Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>()
            var second: Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>? = Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>()
            _ = first?.allocate(.hole)
            _ = second?.allocate(.hole)
            Self.record("Machine.Builder.build()", expected: 0) {
                if let builder = first.take() {
                    Benchmark.consume(builder.build())
                } else if let builder = second.take() {
                    Benchmark.consume(builder.build())
                }
            }
        }

        @Test
        func `Machine.Program.subscript(_:) reads a node`() {
            var builder = Machine.Builder<Int, CancellationError, Machine.Capture.Mode.Reference>()
            let id = builder.allocate(.hole)
            let program = builder.build()
            Self.record("Machine.Program.subscript(_:)", expected: 0) {
                Benchmark.consume(program[id])
            }
        }

        @Test
        func `Machine.Transform.Erased.init(capture:) keeps its closure in mode Reference`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int) -> Int = { $0 }
            let capture = store.insert(function)
            Self.record("Machine.Transform.Erased.init(capture: Machine.Capture.ID<@Sendable (In) -> Out>)", expected: 1) {
                Benchmark.consume(Machine.Transform.Erased<Machine.Capture.Mode.Reference>(capture: capture))
            }
        }

        @Test
        func `Machine.Transform.Throwing.init(capture:) keeps its closure in mode Reference`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int) throws(CancellationError) -> Int = { (value: Int) throws(CancellationError) -> Int in value }
            let capture = store.insert(function)
            Self.record("Machine.Transform.Throwing.init(capture: Machine.Capture.ID<@Sendable (In) throws(Failure) -> Out>)", expected: 1) {
                Benchmark.consume(Machine.Transform.Throwing<Machine.Capture.Mode.Reference, CancellationError>(capture: capture))
            }
        }

        @Test
        func `Machine.Combine.Erased.init(capture:) keeps its closure in mode Reference`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int, Int) -> Int = { first, _ in first }
            let capture = store.insert(function)
            Self.record("Machine.Combine.Erased.init(capture: Machine.Capture.ID<@Sendable (A, B) -> Out>)", expected: 1) {
                Benchmark.consume(Machine.Combine.Erased<Machine.Capture.Mode.Reference>(capture: capture))
            }
        }

        @Test
        func `Machine.Finalize.Array.init(capture:) keeps its closure in mode Reference`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable ([Machine.Value<Machine.Capture.Mode.Reference>]) -> [Int] = { _ in [] }
            let capture = store.insert(function)
            Self.record("Machine.Finalize.Array.init(capture: Machine.Capture.ID<@Sendable ([Machine.Value<Mode>]) -> [T]>)", expected: 1) {
                Benchmark.consume(Machine.Finalize.Array<Machine.Capture.Mode.Reference>(capture: capture))
            }
        }

        @Test
        func `Machine.Next.Erased.init(capture:) keeps its closure in mode Reference`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int) -> Int = { $0 }
            let capture = store.insert(function)
            Self.record("Machine.Next.Erased.init(capture: Machine.Capture.ID<@Sendable (In) -> NodeID>)", expected: 1) {
                Benchmark.consume(Machine.Next.Erased<Machine.Capture.Mode.Reference, Int>(capture: capture))
            }
        }

        @Test
        func `Machine.Transform.Erased.init(capture:) keeps its closure in mode Unchecked`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Unchecked>()
            let function: (Int) -> Int = { $0 }
            let capture = store.insert(function)
            Self.record("Machine.Transform.Erased.init(capture: Machine.Capture.ID<(In) -> Out>)", expected: 1) {
                Benchmark.consume(Machine.Transform.Erased<Machine.Capture.Mode.Unchecked>(capture: capture))
            }
        }

        @Test
        func `Machine.Transform.Throwing.init(capture:) keeps its closure in mode Unchecked`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Unchecked>()
            let function: (Int) throws(CancellationError) -> Int = { (value: Int) throws(CancellationError) -> Int in value }
            let capture = store.insert(function)
            Self.record("Machine.Transform.Throwing.init(capture: Machine.Capture.ID<(In) throws(Failure) -> Out>)", expected: 1) {
                Benchmark.consume(Machine.Transform.Throwing<Machine.Capture.Mode.Unchecked, CancellationError>(capture: capture))
            }
        }

        @Test
        func `Machine.Combine.Erased.init(capture:) keeps its closure in mode Unchecked`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Unchecked>()
            let function: (Int, Int) -> Int = { first, _ in first }
            let capture = store.insert(function)
            Self.record("Machine.Combine.Erased.init(capture: Machine.Capture.ID<(A, B) -> Out>)", expected: 1) {
                Benchmark.consume(Machine.Combine.Erased<Machine.Capture.Mode.Unchecked>(capture: capture))
            }
        }

        @Test
        func `Machine.Finalize.Array.init(capture:) keeps its closure in mode Unchecked`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Unchecked>()
            let function: ([Machine.Value<Machine.Capture.Mode.Unchecked>]) -> [Int] = { _ in [] }
            let capture = store.insert(function)
            Self.record("Machine.Finalize.Array.init(capture: Machine.Capture.ID<([Machine.Value<Mode>]) -> [T]>)", expected: 1) {
                Benchmark.consume(Machine.Finalize.Array<Machine.Capture.Mode.Unchecked>(capture: capture))
            }
        }

        @Test
        func `Machine.Next.Erased.init(capture:) keeps its closure in mode Unchecked`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Unchecked>()
            let function: (Int) -> Int = { $0 }
            let capture = store.insert(function)
            Self.record("Machine.Next.Erased.init(capture: Machine.Capture.ID<(In) -> NodeID>)", expected: 1) {
                Benchmark.consume(Machine.Next.Erased<Machine.Capture.Mode.Unchecked, Int>(capture: capture))
            }
        }

        @Test
        func `Machine.Transform.Erased.apply(using:_:) runs its closure`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int) -> Int = { $0 }
            let capture = store.insert(function)
            let erased = Machine.Transform.Erased<Machine.Capture.Mode.Reference>(capture: capture)
            let frozen = store.freeze()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Transform.Erased.apply(using:_:)", expected: 3) {
                Benchmark.consume(erased.apply(using: frozen, value))
            }
        }

        @Test
        func `Machine.Transform.Throwing.apply(using:_:) runs its closure`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int) throws(CancellationError) -> Int = { (value: Int) throws(CancellationError) -> Int in value }
            let capture = store.insert(function)
            let erased = Machine.Transform.Throwing<Machine.Capture.Mode.Reference, CancellationError>(capture: capture)
            let frozen = store.freeze()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Transform.Throwing.apply(using:_:)", expected: 3) {
                do throws(CancellationError) {
                    Benchmark.consume(try erased.apply(using: frozen, value))
                } catch {
                    Issue.record("the closure does not throw")
                }
            }
        }

        @Test
        func `Machine.Combine.Erased.combine(using:_:_:) runs its closure`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int, Int) -> Int = { first, _ in first }
            let capture = store.insert(function)
            let erased = Machine.Combine.Erased<Machine.Capture.Mode.Reference>(capture: capture)
            let frozen = store.freeze()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Combine.Erased.combine(using:_:_:)", expected: 3) {
                Benchmark.consume(erased.combine(using: frozen, value, value))
            }
        }

        @Test
        func `Machine.Finalize.Array.finalize(using:_:) runs its closure`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable ([Machine.Value<Machine.Capture.Mode.Reference>]) -> [Int] = { _ in [] }
            let capture = store.insert(function)
            let erased = Machine.Finalize.Array<Machine.Capture.Mode.Reference>(capture: capture)
            let frozen = store.freeze()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Finalize.Array.finalize(using:_:)", expected: 3) {
                Benchmark.consume(erased.finalize(using: frozen, []))
            }
        }

        @Test
        func `Machine.Next.Erased.next(using:_:) runs its closure`() {
            var store = Machine.Capture.Store<Machine.Capture.Mode.Reference>()
            let function: @Sendable (Int) -> Int = { $0 }
            let capture = store.insert(function)
            let erased = Machine.Next.Erased<Machine.Capture.Mode.Reference, Int>(capture: capture)
            let frozen = store.freeze()
            let value = Machine.Value<Machine.Capture.Mode.Reference>.make(1)
            Self.record("Machine.Next.Erased.next(using:_:)", expected: 0) {
                Benchmark.consume(erased.next(using: frozen, value))
            }
        }
    }
#endif
