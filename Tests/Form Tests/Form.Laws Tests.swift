import Coder
import Form
import Form_Test_Support
import Testing

@Suite
struct `Form.Laws Tests` {

    struct Broken: Form.Coding {
        typealias Input = Form.Node
        typealias Output = Int
        typealias Buffer = Form.Node
        typealias Failure = Form.Error

        var shape: Form.Shape = .scalar(.integer)
        var inner: Form.Shape = .scalar(.integer)
        var written: Form.Node = .value("1")

        func shape(in _: inout Form.Shape.Trail) -> Form.Shape { inner }

        func parse(_ input: inout Form.Node) throws(Form.Error) -> Int { try Int.fields.parse(&input) }

        func serialize(_: borrowing Int, into buffer: inout Form.Node) throws(Form.Error) { buffer = written }
    }

    struct Shouted: Form.Coded, Equatable {
        static var fields: Map<String, Shouted, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>().map(to: { Shouted(text: $0) }, from: { $0.text.uppercased() })
        }

        var text: String
    }

    static func holds<Coding: Form.Coding>(_ coding: Coding, _ values: [Coding.Output]) -> Bool where Coding.Output: Equatable {
        Form.Laws.shape(of: coding)
            && values.allSatisfy { Form.Laws.reading(coding, givesBack: $0) && Form.Laws.shape(of: coding, holds: $0) }
    }

    static func shape(_ shape: Form.Shape, holds node: Form.Node) -> Bool {
        Form.Laws.shape(of: Broken(shape: shape, inner: shape, written: node), holds: 1)
    }

    static func record(_ places: (Form.Node.Place, Bool)...) -> Form.Shape {
        .record(places.map { Form.Shape.Member($0.0, .scalar(.integer), isRequired: $0.1) })
    }

    @Test
    func `each coder of a value obeys the laws of a coding`() {
        #expect(Self.holds(Bool.fields, [true, false]))
        #expect(Self.holds(Int.fields, [.min, 0, .max]))
        #expect(Self.holds(UInt64.fields, [0, .max]))
        #expect(Self.holds(Double.fields, [-1.5, 0, .greatestFiniteMagnitude, .infinity]))
        #expect(Self.holds(String.fields, ["", "a b", "é[0]"]))
    }

    @Test
    func `each coder of several values obeys the laws of a coding`() {
        #expect(Self.holds(Form.Array(Int.fields), [[], [1], [1, -2, 3]]))
        #expect(Self.holds(Form.Repeated(Int.fields), [[], [1], [1, -2, 3]]))
        #expect(Self.holds(Form.Numbered(Int.fields), [[], [1], [1, -2, 3]]))
        #expect(Self.holds(Form.Numbered(Int.fields, under: "member"), [[], [1], [1, -2, 3]]))
        #expect(Self.holds(Form.Dictionary(Form.Array(Int.fields)), [[:], ["a": [1], "b": [2, 3]]]))
        #expect(Self.holds(Form.Optional(Int.fields), [nil, 1]))
        #expect(Self.holds(Form.Optional(Int.fields, nulls: .written), [nil, 1]))
    }

    @Test
    func `a record obeys the law of a shape wherever its members stand`() {
        let record = Form.Record(
            Form.Member("user[id]", Int.fields),
            Form.Member("note", Form.Optional(String.fields)),
            Form.Member(prefixed: "meta_", Form.Dictionary(Int.fields)),
            Form.Member(others: Form.Node.Claim(keys: ["user", "note"], prefixes: ["meta_"]), Form.Dictionary(String.fields))
        )
        #expect(Form.Laws.shape(of: record))
        #expect(Form.Laws.shape(of: record, holds: (7, "a", ["x": 1], ["rest": "b"])))
        #expect(Form.Laws.shape(of: record, holds: (7, nil, [:], [:])))
    }

    @Test
    func `each coded type obeys the law of a coded type`() {
        #expect([true, false].allSatisfy { Form.Laws.text(of: $0) })
        #expect([Int.min, 0, .max].allSatisfy { Form.Laws.text(of: $0, in: .dotted) })
        #expect([Int32.min, .max].allSatisfy { Form.Laws.text(of: $0) })
        #expect([Int64.min, .max].allSatisfy { Form.Laws.text(of: $0) })
        #expect([UInt.min, .max].allSatisfy { Form.Laws.text(of: $0) })
        #expect([UInt32.min, .max].allSatisfy { Form.Laws.text(of: $0) })
        #expect([UInt64.min, .max].allSatisfy { Form.Laws.text(of: $0) })
        #expect([-1.5, 0.1, .leastNonzeroMagnitude].allSatisfy { Form.Laws.text(of: $0) })
        #expect(["", "a b&c=d+e%", "é\n"].allSatisfy { Form.Laws.text(of: $0) })
        #expect([[], [1, 2]].allSatisfy { Form.Laws.text(of: $0) })
        #expect([[:], ["a": [1, 2]]].allSatisfy { Form.Laws.text(of: $0) })
    }

    @Test
    func `a coding that writes another value breaks the law of reading`() {
        #expect(Form.Laws.reading(Broken(), givesBack: 1))
        #expect(!Form.Laws.reading(Broken(), givesBack: 2))
        #expect(!Form.Laws.reading(Broken(written: .empty), givesBack: 1))
        #expect(!Form.Laws.shape(of: Form.Dictionary(Int.fields), holds: ["": 1]))
    }

    @Test
    func `a coding whose shape depends on the trail breaks the law of a shape`() {
        #expect(!Form.Laws.shape(of: Broken(inner: .any)))
    }

    @Test
    func `a coding that writes what its shape does not hold breaks the law of a shape`() {
        #expect(Self.shape(.any, holds: .values(["a", "b"])))
        #expect(!Self.shape(.scalar(.text), holds: .values(["a", "b"])))
        #expect(!Self.shape(.scalar(.integer), holds: .value("1.5")))
        #expect(!Self.shape(.scalar(.number), holds: .value("one")))
        #expect(!Self.shape(.scalar(.boolean), holds: .value("1")))
        #expect(!Self.shape(.dictionary(.any), holds: .value("1")))
        #expect(!Self.shape(.removable(.scalar(.integer)), holds: .value("x")))
        #expect(!Self.shape(.array(.any, .indexed), holds: .value("1")))
        #expect(!Self.shape(.array(.any, .indexed), holds: .members([Form.Node.Member(key: "1", node: .value("a"))])))
        #expect(!Self.shape(.array(.any, .repeated), holds: .members([])))
        #expect(!Self.shape(.array(.any, .numbered(under: "member")), holds: .members([Form.Node.Member(key: "1", node: .value("a"))])))
        #expect(Self.shape(.array(.scalar(.integer), .joined(by: ",")), holds: .value("1,2")))
        #expect(Self.shape(.array(.scalar(.integer), .joined(by: ",")), holds: .empty))
        #expect(!Self.shape(.array(.scalar(.integer), .joined(by: ",")), holds: .value("1,x")))
        #expect(!Self.shape(.array(.any, .joined(by: ",")), holds: .values(["1", "2"])))
    }

    @Test
    func `a record that misses a required member or writes one it does not tell breaks the law of a shape`() {
        let written = Form.Node.members([Form.Node.Member(key: "a", node: .value("1"))])
        #expect(Self.shape(Self.record((.named("a"), true)), holds: written))
        #expect(Self.shape(Self.record((.named("a"), true), (.named("b"), false)), holds: written))
        #expect(!Self.shape(Self.record((.named("a"), true), (.named("b"), true)), holds: written))
        #expect(!Self.shape(Self.record(), holds: written))
        #expect(!Self.shape(Self.record((.prefixed("a"), false)), holds: written))
        #expect(!Self.shape(Self.record(), holds: .value("1")))
    }

    @Test
    func `a reference holds what the shape of its name holds`() {
        let node = Form.Shape.named("Node", .record([Form.Shape.Member(.named("next"), .optional(.reference("Node")), isRequired: false)]))
        let one = Form.Node.members([Form.Node.Member(key: "next", node: .value("x"))])
        let two = Form.Node.members([Form.Node.Member(key: "next", node: .members([Form.Node.Member(key: "next", node: .empty)]))])
        #expect(Self.shape(node, holds: two))
        #expect(!Self.shape(node, holds: one))
        #expect(!Self.shape(.reference("Node"), holds: two))
    }

    @Test
    func `a coded type that writes another text breaks the law of a coded type`() {
        #expect(Form.Laws.text(of: Shouted(text: "A")))
        #expect(!Form.Laws.text(of: Shouted(text: "a")))
        #expect(!Form.Laws.text(of: [[Int]()]))
    }
}
