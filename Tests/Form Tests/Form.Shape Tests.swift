#if Macros
    import Form
    import Form_Macros
    import Testing

    enum `Form.Shape Tests` {}

    extension `Form.Shape Tests` {
        struct Unshaped<Value: Form.Coding>: Form.Coding {
            typealias Input = Form.Node
            typealias Output = Value.Output
            typealias Buffer = Form.Node
            typealias Failure = Form.Error

            let value: Value

            init(_ value: Value) { self.value = value }

            func parse(_ input: inout Form.Node) throws(Form.Error) -> Value.Output { try value.parse(&input) }

            func serialize(_ output: borrowing Value.Output, into buffer: inout Form.Node) throws(Form.Error) {
                try value.serialize(output, into: &buffer)
            }
        }

        @Form
        struct Node: Form.Coded, Equatable, Sendable {
            var children: [Node]?
        }

        @Form
        struct Directory: Form.Coded, Equatable, Sendable {
            var entries: [String: Directory]?
        }

        @Form
        struct Branch: Form.Coded, Equatable, Sendable {
            var leaves: [Leaf]?
        }

        @Form
        struct Leaf: Form.Coded, Equatable, Sendable {
            var branches: [Branch]?
        }

        @Form
        struct Forest: Form.Coded, Equatable, Sendable {
            var first: Node?
            var second: Node?
        }

        @Form
        struct Point: Form.Coded, Equatable, Sendable {
            var x: Int
        }

        @Form
        struct Segment: Form.Coded, Equatable, Sendable {
            var from: Point
            var to: Point
        }
    }

    extension `Form.Shape Tests` {
        static func member(_ name: String, _ shape: Form.Shape, isRequired: Bool = false) -> Form.Shape.Member {
            Form.Shape.Member(.named(name), shape, isRequired: isRequired)
        }

        static func list(_ element: Form.Shape) -> Form.Shape { .optional(.array(element, .indexed)) }

        static var node: Form.Shape {
            .named("Node", .record([member("children", list(.reference("Node")))]))
        }

        @Test
        static func `a type that holds a list of itself refers to its own name`() {
            #expect(Node.fields.shape == node)
        }

        @Test
        static func `a type that holds a dictionary of itself refers to its own name`() {
            let entries = Form.Shape.optional(.dictionary(.reference("Directory")))
            #expect(Directory.fields.shape == .named("Directory", .record([member("entries", entries)])))
        }

        @Test
        static func `two types that hold each other are both named`() {
            let leaf = Form.Shape.named("Leaf", .record([member("branches", list(.reference("Branch")))]))
            #expect(Branch.fields.shape == .named("Branch", .record([member("leaves", list(leaf))])))
        }

        @Test
        static func `a type that holds itself is named once`() {
            let second = member("second", .optional(.reference("Node")))
            #expect(Forest.fields.shape == .record([member("first", .optional(node)), second]))
        }

        @Test
        static func `a type that does not hold itself has no name`() {
            let point = Form.Shape.record([member("x", .scalar(.integer), isRequired: true)])
            let ends = [member("from", point, isRequired: true), member("to", point, isRequired: true)]
            #expect(Segment.fields.shape == .record(ends))
        }

        @Test
        static func `each coder tells the shape of what it reads`() {
            let text = Form.Shape.scalar(.text)

            #expect(Form.Array(String.fields).shape == .array(text, .indexed))
            #expect(Form.Dictionary(String.fields).shape == .dictionary(text))
            #expect(Form.Repeated(String.fields).shape == .array(text, .repeated))
            #expect(Form.Numbered(String.fields, under: "member").shape == .array(text, .numbered(under: "member")))
            #expect(Form.Optional(String.fields).shape == .optional(text))
            #expect(String.fields.map(to: { $0 }, from: { $0 }).shape == text)
            #expect(Form.Member("x", Int.fields).shape == member("x", .scalar(.integer), isRequired: true))
            #expect(Form.Entry(Int.fields).shape == .record([member("key", text, isRequired: true), member("value", .scalar(.integer), isRequired: true)]))
        }

        @Test
        static func `a coder that tells no shape may read anything`() {
            #expect(Unshaped(String.fields).shape == .any)
        }

        @Test
        static func `a shape without its name is the shape it names`() {
            #expect(node.unnamed == .record([member("children", list(.reference("Node")))]))
            #expect(Form.Shape.any.unnamed == .any)
        }

        @Test
        static func `a name of a shape leads back to the type it was given`() {
            var trail = Form.Shape.Trail()
            _ = Node.fields.shape(in: &trail)

            #expect(trail.identity(of: "Node") != nil)
            #expect(trail.identity(of: "Point") == nil)
        }

        #if os(macOS) || os(Linux) || os(Windows)
            @Test
            static func `the shape of a type that holds itself ends`() async {
                await #expect(processExitsWith: .success) {
                    _ = `Form.Shape Tests`.Node.fields.shape
                    _ = `Form.Shape Tests`.Directory.fields.shape
                    _ = `Form.Shape Tests`.Branch.fields.shape
                }
            }
        #endif
    }
#endif
