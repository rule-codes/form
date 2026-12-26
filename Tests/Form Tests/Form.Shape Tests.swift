#if Macros
    import Form
    import Form_Macros
    import Testing

    enum `Form.Shape Tests` {}

    extension `Form.Shape Tests` {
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
