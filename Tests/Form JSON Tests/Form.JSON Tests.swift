#if JSON && Macros
    import Form
    import Form_JSON
    import Form_Macros
    import JSON
    import Testing

    @Suite
    struct `Form.JSON Tests` {
        @Suite
        struct Unit {}
    }

    @Form(keys: .snake, arrays: .repeated)
    struct Search: Form.Coded, Equatable {
        var text: String
        var pageSize: Int?
        var isExact: Bool?
        var tags: [String]?
        var within: Range?

        @Form(keys: .snake)
        struct Range: Form.Coded, Equatable {
            var below: Double?
        }
    }

    @Form
    struct Letter: Form.Coded, Equatable {
        var to: [String]
        @Prefixed("h:")
        var headers: [String: String]
        @Remaining
        var others: [String: String]
    }

    @Form
    struct Tree: Form.Coded, Equatable {
        var name: String
        var children: [Tree]?
        var named: [String: Tree]?
    }

    private struct Cleared: Form.Coding {
        typealias Input = Form.Node
        typealias Output = Int?
        typealias Buffer = Form.Node
        typealias Failure = Form.Error

        var shape: Form.Shape { .removable(.scalar(.integer)) }

        func parse(_ input: inout Form.Node) throws(Form.Error) -> Int? { input == .value("") ? nil : try Int.fields.parse(&input) }

        func serialize(_ output: borrowing Int?, into buffer: inout Form.Node) throws(Form.Error) {
            if let value = copy output { try Int.fields.serialize(value, into: &buffer) } else { buffer = .value("") }
        }
    }

    extension `Form.JSON Tests`.Unit {
        @Test
        func `null removes a value the form removes with an empty text`() throws {
            let fields = Form.Record(Form.Member("limit", Cleared()))

            #expect(try Form.JSON(fields).parse(json: .object([("limit", .null)])) == nil)
            #expect(try Form.JSON(fields).parse(json: JSON.parse(#"{"limit":5}"#)) == 5)
            #expect(try Form.JSON(fields).json(nil).serialize() == #"{"limit":null}"#)
        }

        @Test
        func `the shape names each member, its kind and whether it is required`() {
            #expect(
                Form.JSON(Search.fields).shape
                    == .object([
                        .init(key: "text", shape: .string, isRequired: true),
                        .init(key: "page_size", shape: .optional(.integer), isRequired: false),
                        .init(key: "is_exact", shape: .optional(.boolean), isRequired: false),
                        .init(key: "tags", shape: .optional(.array(.string)), isRequired: false),
                        .init(
                            key: "within",
                            shape: .optional(.object([.init(key: "below", shape: .optional(.number), isRequired: false)])),
                            isRequired: false
                        ),
                    ])
            )
        }

        @Test
        func `JSON reads as the value the form describes, and writes back as the same JSON`() throws {
            let text = #"{"text":"5","page_size":20,"is_exact":true,"tags":["a","b"],"within":{"below":1.5}}"#
            let value = try Form.JSON(Search.fields).parse(json: try JSON.parse(text))

            #expect(value == Search(text: "5", pageSize: 20, isExact: true, tags: ["a", "b"], within: .init(below: 1.5)))
            #expect(try Form.JSON(Search.fields).json(value) == JSON.parse(text))
        }

        @Test
        func `an absent member stays absent, and a missing or mistyped one is refused by name`() throws {
            #expect(try Form.JSON(Search.fields).parse(json: .object([("text", .string("a"))])) == Search(text: "a"))
            #expect(throws: JSON.Error.missingKey("text")) { try Form.JSON(Search.fields).parse(json: .object([])) }
            #expect(throws: JSON.Error.self) { try Form.JSON(Search.fields).parse(json: try JSON.parse(#"{"text":5}"#)) }
        }

        @Test
        func `members with a prefix are one object, and members no other takes stand beside them`() throws {
            let text = #"{"to":["a","b"],"h:":{"X-Tag":"1"},"v":"2"}"#
            let letter = try Form.JSON(Letter.fields).parse(json: try JSON.parse(text))

            #expect(letter == Letter(to: ["a", "b"], headers: ["X-Tag": "1"], others: ["v": "2"]))
            #expect(try Form.JSON(Letter.fields).json(letter) == JSON.parse(text))
        }

        @Test
        func `a list counted from 1 reads from a JSON list and writes one`() throws {
            let fields = Form.Record(Form.Member("Tags", Form.Numbered(String.fields, under: "member")))

            #expect(try Form.JSON(fields).parse(json: try JSON.parse(#"{"Tags":["a","b"]}"#)) == ["a", "b"])
            #expect(try Form.JSON(fields).json(["a", "b"]) == JSON.parse(#"{"Tags":["a","b"]}"#))
        }
    }
#endif
