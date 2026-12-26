#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Decimal
    import Form
    import Form_Decimal
    import Testing

    extension Allocations {

        @Test
        func `Decimal::Decimal.Format128.fields allocates 1`() {
            // CEILING: What is returned or written is made of new arrays, texts or boxes, one allocation each.
            Self.record("Decimal::Decimal.Format128.fields", expected: 1) { Benchmark.consume(Decimal::Decimal.Format128.fields) }
        }
    }
#endif
