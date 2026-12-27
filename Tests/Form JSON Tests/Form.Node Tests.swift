#if JSON
    import Form
    import Form_JSON
    import JSON
    import Testing

    @Suite
    struct `Form.Node Tests` {
        struct Whole: Form.Coding {
            typealias Input = Form.Node
            typealias Output = Form.Node
            typealias Buffer = Form.Node
            typealias Failure = Form.Error

            let shape: Form.Shape

            func parse(_ input: inout Form.Node) throws(Form.Error) -> Form.Node { input }

            func serialize(_ output: borrowing Form.Node, into buffer: inout Form.Node) throws(Form.Error) { buffer = copy output }
        }

        struct Unshaped<Value: Form.Coding>: Form.Coding {
            typealias Input = Form.Node
            typealias Output = Value.Output
            typealias Buffer = Form.Node
            typealias Failure = Form.Error

            let value: Value

            func parse(_ input: inout Form.Node) throws(Form.Error) -> Value.Output { try value.parse(&input) }

            func serialize(_ output: borrowing Value.Output, into buffer: inout Form.Node) throws(Form.Error) {
                try value.serialize(output, into: &buffer)
            }
        }

        static func members(_ members: KeyValuePairs<String, Form.Node>) -> Form.Node {
            .members(members.map { Form.Node.Member(key: $0.key, node: $0.value) })
        }

        static let text = Form.Shape.scalar(.text)
        static let tree = Form.Shape.named("Tree", .record([.init(.named("next"), .optional(.reference("Tree")), isRequired: false)]))
        static let record = Form.Shape.record([
            .init(.named("a"), .scalar(.integer), isRequired: true),
            .init(.named("b"), .optional(text), isRequired: false),
            .init(.prefixed("h:"), .dictionary(text), isRequired: false),
            .init(.others(.init(keys: ["a", "b"], prefixes: ["h:"])), .dictionary(text), isRequired: false),
        ])
    }

    extension `Form.Node Tests` {
        @Test(
            arguments: [
                (text, #""x""#, .value("x")),
                (.scalar(.integer), "5", .value("5")),
                (.scalar(.number), "1.5", .value("1.5")),
                (.scalar(.boolean), "true", .value("true")),
                (.optional(text), "null", .empty),
                (.optional(text), #""x""#, .value("x")),
                (.removable(text), "null", .value("")),
                (.removable(text), #""x""#, .value("x")),
                (.dictionary(text), #"{"k":"v","l":"w"}"#, members(["k": .value("v"), "l": .value("w")])),
                (.dictionary(text), "{}", .empty),
                (.array(text, .indexed), #"["x","y"]"#, members(["0": .value("x"), "1": .value("y")])),
                (.array(text, .indexed), "[]", .empty),
                (.array(text, .repeated), #"["x","y"]"#, .values(["x", "y"])),
                (.array(text, .repeated), #"["x"]"#, .value("x")),
                (.array(text, .repeated), "[]", .empty),
                (.array(text, .joined(by: ",")), #"["x","y"]"#, .value("x,y")),
                (.array(text, .joined(by: ",")), "[]", .empty),
                (.array(text, .numbered(under: nil)), #"["x","y"]"#, members(["1": .value("x"), "2": .value("y")])),
                (.array(text, .numbered(under: "member")), #"["x","y"]"#, members(["member": members(["1": .value("x"), "2": .value("y")])])),
                (tree, #"{"next":{"next":{}}}"#, .empty),
                (.reference("nowhere"), #""x""#, .value("x")),
                (record, #"{"a":1,"b":"x","h:":{"k":"v"},"c":"y"}"#, members(["a": .value("1"), "b": .value("x"), "h:k": .value("v"), "c": .value("y")])),
                (record, #"{"a":1}"#, members(["a": .value("1")])),
            ] as [(Form.Shape, String, Form.Node)]
        )
        func `JSON and the form node of its shape are read and written as each other`(shape: Form.Shape, json: String, node: Form.Node) throws {
            let form = Form.JSON(Whole(shape: shape))
            #expect(try form.parse(json: JSON.parse(json)) == node)
            if shape != Self.tree { #expect(try form.json(node).serialize() == json) }
        }

        @Test
        func `a null of no told shape is an empty member, and a number and a truth are their texts`() throws {
            let node = try Form.JSON(Whole(shape: .any)).parse(json: JSON.parse(#"{"a":null,"b":2,"c":false}"#))
            #expect(node == Self.members(["a": .empty, "b": .value("2"), "c": .value("false")]))
        }

        @Test
        func `a list of no told shape is read by its indices, and so is written as an object`() throws {
            let form = Form.JSON(Whole(shape: .any))
            let node = Self.members(["a": Self.members(["0": .value("x"), "1": Self.members(["b": .value("y")])])])
            #expect(try form.parse(json: JSON.parse(#"{"a":["x",{"b":"y"}]}"#)) == node)
            #expect(try form.json(node).serialize() == #"{"a":{"0":"x","1":{"b":"y"}}}"#)
        }

        @Test
        func `a name refers to its shape wherever the shape was named`() throws {
            let point = Form.Shape.named("Point", .record([.init(.named("x"), .scalar(.integer), isRequired: true)]))
            let line = Form.Shape.named("Line", .record([.init(.named("width"), .named("Width", .scalar(.integer)), isRequired: true)]))
            let shape = Form.Shape.record([
                .init(.named("points"), .dictionary(point), isRequired: true),
                .init(.named("line"), line, isRequired: true),
                .init(.named("end"), .reference("Point"), isRequired: true),
                .init(.named("gap"), .reference("Width"), isRequired: true),
            ])
            let json = #"{"points":{"a":{"x":1}},"line":{"width":2},"end":{"x":3},"gap":4}"#
            let form = Form.JSON(Whole(shape: shape))
            #expect(try form.json(form.parse(json: JSON.parse(json))).serialize() == json)
            #expect(throws: JSON.Error.typeMismatch(expected: "integer", got: #""4""#)) {
                try form.parse(json: JSON.parse(#"{"points":{},"line":{"width":2},"end":{"x":3},"gap":"4"}"#))
            }
        }

        @Test
        func `an empty numbered list reads as its name alone`() throws {
            #expect(try Form.JSON(Whole(shape: .array(Self.text, .numbered(under: "member")))).parse(json: JSON.parse("[]")) == .value(""))
        }

        @Test
        func `a tree is written through its name at each level`() throws {
            let node = Self.members(["next": Self.members(["next": .value("x")])])
            #expect(try Form.JSON(Whole(shape: Self.tree)).json(node).serialize() == #"{"next":{"next":{}}}"#)
        }

        @Test(
            arguments: [
                (text, .empty, "null"),
                (text, .values(["x", "y"]), #"["x","y"]"#),
                (.any, .empty, "null"),
                (.any, members(["a": .empty]), #"{"a":null}"#),
                (.dictionary(text), .value("x"), "{}"),
                (.array(text, .indexed), .value("x"), "[]"),
                (.record([.init(.named("a"), text, isRequired: true)]), .empty, #"{"a":null}"#),
                (.record([.init(.named("a"), text, isRequired: false)]), .empty, "{}"),
                (.record([.init(.others(.init(keys: [])), text, isRequired: true)]), .empty, "{}"),
            ] as [(Form.Shape, Form.Node, String)]
        )
        func `a node that does not have its shape is written as what it holds`(shape: Form.Shape, node: Form.Node, json: String) throws {
            #expect(try Form.JSON(Whole(shape: shape)).json(node).serialize() == json)
        }

        @Test(
            arguments: [
                (text, "5", .typeMismatch(expected: "text", got: "5")),
                (.scalar(.integer), #""5""#, .typeMismatch(expected: "integer", got: #""5""#)),
                (.scalar(.number), "true", .typeMismatch(expected: "number", got: "true")),
                (.scalar(.boolean), "1", .typeMismatch(expected: "boolean", got: "1")),
                (.dictionary(text), "[]", .typeMismatch(expected: "object", got: "[]")),
                (.array(text, .indexed), "{}", .typeMismatch(expected: "array", got: "{}")),
                (record, "1", .typeMismatch(expected: "object", got: "1")),
                (record, #"{"b":"x"}"#, .missingKey("a")),
                (record, #"{"a":null}"#, .missingKey("a")),
                (.array(.dictionary(text), .repeated), #"[{"k":"v"}]"#, .typeMismatch(expected: "a list of single values", got: "a list of records or lists")),
                (
                    .record([.init(.named("a"), text, isRequired: true), .init(.named("a"), text, isRequired: true)]), #"{"a":"x"}"#,
                    .typeMismatch(expected: "one value of a", got: "more")
                ),
            ] as [(Form.Shape, String, JSON.Error)]
        )
        func `JSON that does not have its shape is refused with what was expected`(shape: Form.Shape, json: String, error: JSON.Error) {
            #expect(throws: error) { try Form.JSON(Whole(shape: shape)).parse(json: JSON.parse(json)) }
        }

        @Test
        func `an error of the form is told as an error of JSON`() {
            let fields = Form.Record(Form.Member("a", Form.Record(Form.Member("b", Int.fields))))
            let form = Form.JSON(Unshaped(value: fields))
            let twice = Form.JSON(Form.Record(Form.Member("a", Int.fields), Form.Member("a", Int.fields)))
            #expect(throws: JSON.Error.missingKey("a.b")) { try form.parse(json: JSON.parse("{}")) }
            #expect(throws: JSON.Error.typeMismatch(expected: "Int", got: "x")) { try form.parse(json: JSON.parse(#"{"a":{"b":"x"}}"#)) }
            #expect(throws: JSON.Error.typeMismatch(expected: "a value", got: "a.b")) { try form.parse(json: JSON.parse(#"{"a":{"b":{"c":1}}}"#)) }
            #expect(throws: JSON.Error.typeMismatch(expected: "one value of a", got: "more")) { try twice.json((1, 2)) }
        }

        @Test
        func `each form shape has its JSON shape, and a name no type was given is kept`() {
            let shape = Form.Shape.named("A", .record([.init(.named("a"), .any, isRequired: true), .init(.named("b"), .removable(.reference("A")), isRequired: false)]))
            let expected = JSON.Shape.named(
                "A",
                .object([.init(key: "a", shape: .any, isRequired: true), .init(key: "b", shape: .optional(.reference("A")), isRequired: false)])
            )
            #expect(JSON.Shape(shape) == expected)
            #expect(Form.JSON(Whole(shape: shape)).shape == expected)
        }

        @Test
        func `a member that is removed is told apart from one that is absent, through a name and an option`() throws {
            let removable = Form.Shape.record([.init(.named("a"), .optional(.named("A", .removable(Self.text))), isRequired: false)])
            let form = Form.JSON(Whole(shape: removable))
            #expect(try form.parse(json: JSON.parse(#"{"a":null}"#)) == Self.members(["a": .value("")]))
            #expect(try form.parse(json: JSON.parse("{}")) == .empty)
        }
    }
#endif
