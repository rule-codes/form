#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Form
    import Form_JSON
    import IETF_RFC_8259
    import JSON
    import Testing

    extension Allocations {
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept1: Form.Scalar<Swift.Int> = Form.Scalar<Int>()
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept2: Form.JSON<Form.Scalar<Swift.Int>> = Form.JSON<Form.Scalar<Int>>(Self.kept1)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept3: JSON::JSON.Shape.Trail = JSON::JSON.Shape.Trail()
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept4: IETF.RFC.`8259`.Value = IETF.RFC.`8259`.Value.null
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept5: JSON::JSON = JSON::JSON(Self.kept4)
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept6: Swift.Int = 1
        // SAFETY: built once and never mutated; the serialized counted calls only read it.
        nonisolated(unsafe) private static let kept7: [Swift.UInt8] = [1, 2, 3]

        @Test
        func `Form.JSON.shape allocates 1`() {
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.JSON.shape", expected: 1) { Benchmark.consume(Self.kept2.shape) }
        }

        @Test
        func `Form.JSON.shape(in:) allocates 1`() {
            var argument1 = Self.kept3
            // CEILING: A shape is an indirect value: each shape it holds is boxed, and the trail keeps what it has passed.
            Self.record("Form.JSON.shape(in:)", expected: 1) { Benchmark.consume(Self.kept2.shape(in: &argument1)) }
        }

        @Test
        func `Form.JSON.parse(json:) allocates 1`() {
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.JSON.parse(json:)", expected: 1) { do { Benchmark.consume(try Self.kept2.parse(json: Self.kept5)) } catch {} }
        }

        @Test
        func `Form.JSON.serialize(_:into:) allocates 1`() {
            var argument1 = Self.kept7
            argument1.reserveCapacity(4096)
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.JSON.serialize(_:into:)", expected: 1) { do { Benchmark.consume(try Self.kept2.serialize(Self.kept6, into: &argument1)) } catch {} }
        }

        @Test
        func `Form.JSON.json(_:) allocates 1`() {
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Form.JSON.json(_:)", expected: 1) { do { Benchmark.consume(try Self.kept2.json(Self.kept6)) } catch {} }
        }
    }
#endif
