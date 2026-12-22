#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Graph
    import Machine
    import Testing

    // CEILING: these calls build the storage they return or keep: the builder's graph and capture store,
    //   the arena's slots, a value's payload and type table, a capture's slot, and the closure that a
    //   finalizer or an adjacency extraction holds.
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
        func `Machine.Node.extract holds its closure`() {
            Self.record("Machine.Node.extract", expected: 1) {
                Benchmark.consume(Machine.Node<Int, CancellationError, Int>.extract)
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
    }
#endif
