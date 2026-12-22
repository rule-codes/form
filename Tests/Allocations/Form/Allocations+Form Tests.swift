#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Form
    import Testing

    extension Allocations {
        static let pairs = [Form.Pair("a", "1"), Form.Pair("b", "2")]
        static let encoded = "a=1&b=2"
        static let coding = Form.Dictionary(Form.Scalar<Int>())
        static let failure = Form.Error.missing(path: ["a", "b"])

        @Test
        func `Form.Coding.parse(_:) with pairs by hand`() {
            Self.record("Form.Coding.parse(_: [Form.Pair])", expected: 4) {
                do { Benchmark.consume(try Self.coding.parse(Self.pairs)) } catch {}
            }
        }

        @Test
        func `Form.Coding.parse(_:) with a string by hand`() {
            Self.record("Form.Coding.parse(_: Swift.String)", expected: 4) {
                do { Benchmark.consume(try Self.coding.parse(Self.encoded)) } catch {}
            }
        }

        @Test
        func `Form.Node.init(_:) by hand`() {
            Self.record("Form.Node.init(_:)", expected: 2) {
                do { Benchmark.consume(try Form.Node(Self.pairs)) } catch {}
            }
        }

        @Test
        func `Form.Error.within(_:) by hand`() {
            Self.record("Form.Error.within(_:)", expected: 1) {
                Benchmark.consume(Self.failure.within("c"))
            }
        }
    }
#endif
