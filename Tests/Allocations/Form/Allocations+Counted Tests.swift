#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Form
    import Testing

    extension Allocations {
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept1: Form.Scalar<Swift.Int> = Form.Scalar<Int>()
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept2: Form.Array<Form.Scalar<Swift.Int>> = Form.Array<Form.Scalar<Int>>(Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept3: Form.Shape.Trail = Form.Shape.Trail()
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept4: Form.Node = Form.Node.empty
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept5: [Swift.Int] = [1, 2, 3]
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept6: Swift.String = "a"
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept7: Form.Pair = Form.Pair(Self.kept6, Self.kept6)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept8: [Form.Pair] = [Self.kept7]
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept9: Form.Notation = Form.Notation.bracketed
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept11: Form.Dictionary<Form.Scalar<Swift.Int>> = Form.Dictionary<Form.Scalar<Int>>(Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept13: Form.Entry<Form.Scalar<Swift.Int>> = Form.Entry<Form.Scalar<Int>>(Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept18: Form.Member<Form.Scalar<Swift.Int>> = Form.Member<Form.Scalar<Int>>(Self.kept6, Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept22: Form.Node.Place = Form.Node.Place.named(Self.kept6)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept23: Form.Numbered<Form.Scalar<Swift.Int>> = Form.Numbered<Form.Scalar<Int>>(Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept24: Form.Optional<Form.Scalar<Swift.Int>> = Form.Optional<Form.Scalar<Int>>(Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept27: Form.Repeated<Form.Scalar<Swift.Int>> = Form.Repeated<Form.Scalar<Int>>(Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept28: Swift.Int.Type = Int.self
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept29: Form.Shape = Form.Shape.any
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept30: Swift.Bool = true
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept31: Form.Shape.Member = Form.Shape.Member(Self.kept22, Self.kept29, isRequired: Self.kept30)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept32: [Form.Shape.Member] = [Self.kept31]

        @Test
        func `Form.Array.shape allocates 2`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Array.shape", expected: 2) { Benchmark.consume(Self.kept2.shape) }
        }

        @Test
        func `Form.Array.shape(in:) allocates 2`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Array.shape(in:)", expected: 2) { Benchmark.consume(Self.kept2.shape(in: &argument1)) }
        }

        @Test
        func `Form.Coding.shape allocates 1`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Coding.shape", expected: 1) { Benchmark.consume(Self.kept1.shape) }
        }

        @Test
        func `Form.Coding.shape(in:) allocates 1`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Coding.shape(in:)", expected: 1) { Benchmark.consume(Self.kept1.shape(in: &argument1)) }
        }

        @Test
        func `Form.Coding.parse(_:in:) allocates 1`() {
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.Coding.parse(_:in:)", expected: 1) { do { Benchmark.consume(try Self.kept1.parse(Self.kept6, in: Self.kept9)) } catch {} }
        }

        @Test
        func `Form.Dictionary.shape allocates 2`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Dictionary.shape", expected: 2) { Benchmark.consume(Self.kept11.shape) }
        }

        @Test
        func `Form.Dictionary.shape(in:) allocates 2`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Dictionary.shape(in:)", expected: 2) { Benchmark.consume(Self.kept11.shape(in: &argument1)) }
        }

        @Test
        func `Form.Entry.shape allocates 4`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Entry.shape", expected: 4) { Benchmark.consume(Self.kept13.shape) }
        }

        @Test
        func `Form.Entry.shape(in:) allocates 4`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Entry.shape(in:)", expected: 4) { Benchmark.consume(Self.kept13.shape(in: &argument1)) }
        }

        @Test
        func `Form.Entry.parse(_:) allocates 1`() {
            var argument1 = Self.kept4
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.Entry.parse(_:)", expected: 1) { do { Benchmark.consume(try Self.kept13.parse(&argument1)) } catch {} }
        }

        @Test
        func `Form.Member.shape allocates 1`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Member.shape", expected: 1) { Benchmark.consume(Self.kept18.shape) }
        }

        @Test
        func `Form.Member.shape(in:) allocates 1`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Member.shape(in:)", expected: 1) { Benchmark.consume(Self.kept18.shape(in: &argument1)) }
        }

        @Test
        func `Form.Node.init(_:in:) allocates 1`() {
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.Node.init(_:in:)", expected: 1) { do { Benchmark.consume(try Form.Node(Self.kept8)) } catch {} }
        }

        @Test
        func `Form.Node.init(encoded:in:) allocates 1`() {
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.Node.init(encoded:in:)", expected: 1) { do { Benchmark.consume(try Form.Node(encoded: Self.kept6)) } catch {} }
        }

        @Test
        func `Form.Numbered.shape allocates 2`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Numbered.shape", expected: 2) { Benchmark.consume(Self.kept23.shape) }
        }

        @Test
        func `Form.Numbered.shape(in:) allocates 2`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Numbered.shape(in:)", expected: 2) { Benchmark.consume(Self.kept23.shape(in: &argument1)) }
        }

        @Test
        func `Form.Numbered.serialize(_:into:) allocates 1`() {
            var argument1 = Self.kept4
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.Numbered.serialize(_:into:)", expected: 1) { do { Benchmark.consume(try Self.kept23.serialize(Self.kept5, into: &argument1)) } catch {} }
        }

        @Test
        func `Form.Optional.shape allocates 2`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Optional.shape", expected: 2) { Benchmark.consume(Self.kept24.shape) }
        }

        @Test
        func `Form.Optional.shape(in:) allocates 2`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Optional.shape(in:)", expected: 2) { Benchmark.consume(Self.kept24.shape(in: &argument1)) }
        }

        @Test
        func `Form.Repeated.shape allocates 2`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Repeated.shape", expected: 2) { Benchmark.consume(Self.kept27.shape) }
        }

        @Test
        func `Form.Repeated.shape(in:) allocates 2`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.Repeated.shape(in:)", expected: 2) { Benchmark.consume(Self.kept27.shape(in: &argument1)) }
        }

        @Test
        func `Form.Shape.Trail.record(_:named:members:) allocates 1`() {
            var copy = Self.kept3
            // CEILING: The list of open records is made with its first record.
            Self.record("Form.Shape.Trail.record(_:named:members:)", expected: 1) { Benchmark.consume((copy.record(Self.kept28, named: Self.kept6, members: { _ in Self.kept32 }) as Form.Shape)) }
        }
    }
#endif
