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
        func `Form.Coding.text(_:) of a record by hand`() {
            let coding = Form.Record(
                Form.Member("response_type", Form.Scalar<Swift.String>()),
                Form.Member("client_id", Form.Scalar<Swift.String>()),
                Form.Member("redirect_uri", Form.Scalar<Swift.String>()),
                Form.Member("state", Form.Scalar<Swift.String>()),
                Form.Member("scope", Form.Scalar<Swift.String>())
            )
            let output = ("code", "a", "https://example.com/a", "a", "a")
            // CEILING: The record holds one array of its members, the encoder takes one array of names and values,
            // and the text is one string: three allocations, however many fields.
            Self.record("Form.Coding.text(_:)", expected: 3) {
                do { Benchmark.consume(try coding.text(output)) } catch {}
            }
        }

        @Test
        func `Form.Error.within(_:) by hand`() {
            Self.record("Form.Error.within(_:)", expected: 1) {
                Benchmark.consume(Self.failure.within("c"))
            }
        }

        @Test
        func `Form.Array.serialize(_:into:) by hand`() {
            let coding = Form.Array(Form.Scalar<Int>())
            let output = [1, 2, 3]
            // CEILING: The node holds the array of its members: one allocation.
            Self.record("Form.Array.serialize(_:into:)", expected: 1) {
                var node = Form.Node.empty
                do { try coding.serialize(output, into: &node) } catch {}
                Benchmark.consume(node)
            }
        }

        @Test
        func `Form.Repeated.serialize(_:into:) by hand`() {
            let coding = Form.Repeated(Form.Scalar<Int>())
            let output = [1, 2, 3]
            // CEILING: The node holds the array of its texts: one allocation.
            Self.record("Form.Repeated.serialize(_:into:)", expected: 1) {
                var node = Form.Node.empty
                do { try coding.serialize(output, into: &node) } catch {}
                Benchmark.consume(node)
            }
        }

        @Test
        func `Form.Dictionary.serialize(_:into:) by hand`() {
            let output = ["b": 2, "a": 1]
            // CEILING: The node holds the array of its members: one allocation.
            Self.record("Form.Dictionary.serialize(_:into:)", expected: 1) {
                var node = Form.Node.empty
                do { try Self.coding.serialize(output, into: &node) } catch {}
                Benchmark.consume(node)
            }
        }

        @Test
        func `Form.Member.read(from:) of a missing member by hand`() {
            let member = Form.Member("a", Form.Scalar<Int>())
            // CEILING: The error names the missing member in the array of its path: one allocation.
            Self.record("Form.Member.read(from:)", expected: 1) {
                do throws(Form.Error) { Benchmark.consume(try member.read(from: .empty)) } catch { Benchmark.consume(error) }
            }
        }

        @Test
        func `Form.Record.init(_:) by hand`() {
            let code = Form.Member("code", Form.Scalar<Swift.String>())
            let count = Form.Member("count", Form.Scalar<Int>())
            Self.record("Form.Record.init(_:)", expected: 0) {
                Benchmark.consume(Form.Record(code, count))
            }
        }

        @Test
        func `Form.Record.parse(_:) by hand`() {
            let coding = Form.Record(
                Form.Member("code", Form.Scalar<Swift.String>()),
                Form.Member("count", Form.Scalar<Int>())
            )
            let node = Form.Node.members([
                Form.Node.Member(key: "code", node: .value("a")),
                Form.Node.Member(key: "count", node: .value("1")),
            ])
            Self.record("Form.Record.parse(_:)", expected: 0) {
                var input = node
                do { Benchmark.consume(try coding.parse(&input)) } catch {}
            }
        }
    }
#endif
