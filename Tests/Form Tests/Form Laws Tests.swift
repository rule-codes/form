#if Macros
    import Coder_Macros
    import Form
    import Form_Macros
    import Testing

    enum `Form Laws Tests` {}

    extension `Form Laws Tests` {
        @Form
        struct Inner: Equatable, Sendable {
            var b: Int
        }

        @Form
        struct Outer: Equatable, Sendable {
            var a: Inner
            var list: [String]
            var map: [String: Int]
            var note: String?
            @Named("other_name") var renamed: Bool
            @Absent(7) var count: Int
        }

        @Form(nulls: .written)
        struct Unset: Equatable, Sendable {
            var note: String?
        }

        @Form(keys: .snake)
        struct Snake: Equatable, Sendable {
            var successURL: String
            var unitAmount: Int
        }

        enum Size: String, Form.Coded, Equatable, Sendable {
            case small
        }

        @Form
        struct Choice: Equatable, Sendable {
            var size: Size?
            var note: String?
        }

        @Form
        struct Weighed: Equatable, Sendable {
            var weight: Double
        }

        static let outer = Outer(a: Inner(b: 1), list: ["x", "y"], map: ["k": 2], note: nil, renamed: true, count: 3)

        @Suite
        struct `Laws` {
            @Test
            func `a nested record is written as a[b]`() throws {
                #expect(try Outer.fields.pairs(outer).contains(Form.Pair("a[b]", "1")))
            }

            @Test
            func `an array is written as a[0], a[1] in its order`() throws {
                let written = try Outer.fields.pairs(outer)
                #expect(written.filter { $0.name.hasPrefix("list") } == [Form.Pair("list[0]", "x"), Form.Pair("list[1]", "y")])
            }

            @Test
            func `a dictionary is written as a[key], keys in byte order`() throws {
                let value = Outer(a: Inner(b: 1), list: [], map: ["b": 2, "a": 1], note: nil, renamed: false, count: 0)
                #expect(try Outer.fields.pairs(value).filter { $0.name.hasPrefix("map") } == [Form.Pair("map[a]", "1"), Form.Pair("map[b]", "2")])
            }

            @Test
            func `a dictionary key with a bracket is refused`() {
                let value = Outer(a: Inner(b: 1), list: [], map: ["a]b": 1], note: nil, renamed: false, count: 0)
                #expect(throws: Form.Error.self) { try Outer.fields.pairs(value) }
            }

            @Test
            func `an empty array, an empty dictionary and an absent optional write nothing and read back`() throws {
                let value = Outer(a: Inner(b: 1), list: [], map: [:], note: nil, renamed: false, count: 0)
                let written = try Outer.fields.pairs(value)
                #expect(written == [Form.Pair("a[b]", "1"), Form.Pair("other_name", "false"), Form.Pair("count", "0")])
                #expect(try Outer.fields.parse(written) == value)
            }

            @Test
            func `an optional with nulls written is written as an empty value and read back as nil`() throws {
                #expect(try Unset.fields.pairs(Unset(note: nil)) == [Form.Pair("note", "")])
                #expect(try Unset.fields.parse([Form.Pair("note", "")]) == Unset(note: nil))
                #expect(try Unset.fields.parse([]) == Unset(note: nil))
            }

            @Test
            func `an empty value reads as absent where the value cannot be empty, and as empty where it can`() throws {
                #expect(try Choice.fields.parse([Form.Pair("size", ""), Form.Pair("note", "")]) == Choice(size: nil, note: ""))
                #expect(throws: Form.Error.self) { try Choice.fields.parse([Form.Pair("size", "large")]) }
            }

            @Test
            func `a key name replaces the property name, and snake keys split words`() throws {
                #expect(try Outer.fields.pairs(outer).contains(Form.Pair("other_name", "true")))
                #expect(try Snake.fields.pairs(Snake(successURL: "u", unitAmount: 1)) == [Form.Pair("success_url", "u"), Form.Pair("unit_amount", "1")])
            }

            @Test
            func `an absent member reads as its absent value`() throws {
                let read = try Outer.fields.parse([Form.Pair("a[b]", "1"), Form.Pair("other_name", "true")])
                #expect(read.count == 7)
            }

            @Test
            func `a round trip gives the same value`() throws {
                #expect(try Outer.fields.parse(Outer.fields.pairs(outer)) == outer)
            }

            @Test
            func `a double is written as its description and read back`() throws {
                #expect(try Weighed.fields.pairs(Weighed(weight: 1.5)) == [Form.Pair("weight", "1.5")])
                #expect(try Weighed.fields.parse([Form.Pair("weight", "1.5")]) == Weighed(weight: 1.5))
            }

            @Test
            func `a name given twice is refused`() {
                #expect(throws: Form.Error.repeated(name: "a[b]")) {
                    try Outer.fields.parse([Form.Pair("a[b]", "1"), Form.Pair("a[b]", "2"), Form.Pair("other_name", "true")])
                }
            }

            @Test
            func `array indices that leave a gap are refused`() {
                #expect(throws: Form.Error.shape(path: ["list", "2"], expected: "an index below 2")) {
                    try Outer.fields.parse([Form.Pair("a[b]", "1"), Form.Pair("other_name", "true"), Form.Pair("list[0]", "x"), Form.Pair("list[2]", "y")])
                }
            }

            @Test
            func `a value that does not read names its path and its text`() {
                #expect(throws: Form.Error.invalid(path: ["a", "b"], value: "one", expected: "Int")) {
                    try Outer.fields.parse([Form.Pair("a[b]", "one"), Form.Pair("other_name", "true")])
                }
            }
        }
    }
#endif
