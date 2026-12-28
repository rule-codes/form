import Form
import Testing

@Suite
struct `Form.Node Tests` {
    struct Whole: Form.Coding {
        typealias Input = Form.Node
        typealias Output = Form.Node
        typealias Buffer = Form.Node
        typealias Failure = Form.Error

        func parse(_ input: inout Form.Node) throws(Form.Error) -> Form.Node { input }

        func serialize(_ output: borrowing Form.Node, into buffer: inout Form.Node) throws(Form.Error) { buffer = copy output }
    }

    static func member(_ key: String, _ node: Form.Node) -> Form.Node { .members([Form.Node.Member(key: key, node: node)]) }

    static func nested(_ levels: Int) -> Form.Node { (0..<levels).reduce(.value("1")) { node, _ in member("a", node) } }

    static func name(_ levels: Int) -> String { "a" + String(repeating: "[a]", count: levels - 1) }

    @Test(
        arguments: [
            ("a", member("a", .value("1"))),
            ("a[b]", member("a", member("b", .value("1")))),
            ("a[b][c]", member("a", member("b", member("c", .value("1"))))),
            ("a[]", member("a", member("", .value("1")))),
            ("a[][b]", member("a", member("", member("b", .value("1"))))),
            ("a[b.c]", member("a", member("b.c", .value("1")))),
        ] as [(String, Form.Node)]
    )
    func `the brackets of a name nest its value`(name: String, node: Form.Node) throws {
        #expect(try Form.Node([Form.Pair(name, "1")]) == node)
        #expect(try Form.Node(encoded: "\(name)=1") == node)
        #expect(node.pairs == [Form.Pair(name, "1")])
    }

    @Test(arguments: ["", "[a]", "a[", "a]", "a[b", "a[b]c", "a[b]c[d]", "a[b]c]", "a[b]]", "a[b[c]", "a[b][c[d]", "a[b][", "a][", "a.b"])
    func `a name whose brackets do not pair is one name`(name: String) throws {
        #expect(try Form.Node([Form.Pair(name, "1")]) == Self.member(name, .value("1")))
    }

    @Test(
        arguments: [
            ("a", member("a", .value("1"))),
            ("a.b", member("a", member("b", .value("1")))),
            ("a.b.c", member("a", member("b", member("c", .value("1"))))),
            ("a[b]", member("a[b]", .value("1"))),
            ("", member("", .value("1"))),
            (".", member(".", .value("1"))),
            (".a", member(".a", .value("1"))),
            ("a.", member("a.", .value("1"))),
            ("a..b", member("a..b", .value("1"))),
        ] as [(String, Form.Node)]
    )
    func `the dots of a dotted name nest its value, and an empty part makes it one name`(name: String, node: Form.Node) throws {
        #expect(try Form.Node([Form.Pair(name, "1")], in: .dotted) == node)
        #expect(node.pairs(in: .dotted) == [Form.Pair(name, "1")])
    }

    @Test
    func `a name given more than once keeps every value in its order`() throws {
        let node = try Form.Node(encoded: "a=1&a=2&a=3")
        #expect(node == Self.member("a", .values(["1", "2", "3"])))
        #expect(node.pairs == [Form.Pair("a", "1"), Form.Pair("a", "2"), Form.Pair("a", "3")])
    }

    @Test
    func `a name that is a value and holds members is refused, in either order`() {
        #expect(throws: Form.Error.repeated(name: "a")) { try Form.Node(encoded: "a[b]=1&a=2") }
        #expect(throws: Form.Error.repeated(name: "a[b]")) { try Form.Node(encoded: "a=1&a[b]=2") }
        #expect(throws: Form.Error.repeated(name: "a[b]")) { try Form.Node(encoded: "a=1&a=2&a[b]=3") }
    }

    @Test
    func `many pairs are read in one pass over them, whether their names differ or repeat`() throws {
        let count = 100_000
        let distinct = try Form.Node((0..<count).map { Form.Pair("a[\($0)]", "1") })
        let repeated = try Form.Node((0..<count).map { _ in Form.Pair("a", "1") })
        #expect(distinct.pairs.count == count)
        #expect(repeated == Self.member("a", .values(Array(repeating: "1", count: count))))
    }

    @Test
    func `a repeated name is found among many names at every level`() throws {
        let names = (0..<20).map { "a[b\($0)]" }
        let node = try Form.Node((names + names).map { Form.Pair($0, "1") })
        let members = (0..<20).map { Form.Node.Member(key: "b\($0)", node: .values(["1", "1"])) }
        #expect(node == Self.member("a", .members(members)))
    }

    @Test
    func `a name is at most 32 levels deep, read and written`() throws {
        #expect(try Form.Node([Form.Pair(Self.name(32), "1")]) == Self.nested(32))
        #expect(try Whole().pairs(Self.nested(32)) == [Form.Pair(Self.name(32), "1")])
        #expect(throws: Form.Error.shape(path: ["a"], expected: "a name at most 32 levels deep")) { try Form.Node([Form.Pair(Self.name(33), "1")]) }
        #expect(throws: Form.Error.shape(path: [], expected: "names at most 32 levels deep")) { try Whole().pairs(Self.nested(33)) }
    }

    @Test
    func `a node without a name gives no pair, and neither does an empty member`() {
        #expect(Form.Node.empty.pairs == [])
        #expect(Form.Node.value("1").pairs == [])
        #expect(Form.Node.values(["1", "2"]).pairs == [])
        #expect(Self.member("a", .empty).pairs == [])
    }

    @Test
    func `a value has no members to give`() {
        #expect(Form.Node.value("1")["a"] == .empty)
        #expect(Form.Node.value("1").members(prefixed: "a") == .empty)
        #expect(Form.Node.value("1").members(outside: .init(keys: [])) == .empty)
        #expect(Self.member("a", .value("1"))["b"] == .empty)
    }

    @Test
    func `the members outside a claim have none of its keys and none of its prefixes`() throws {
        let node = try Form.Node(encoded: "a=1&h:b=2&c=3")
        #expect(node.members(outside: .init(keys: ["a"], prefixes: ["h:"])) == Self.member("c", .value("3")))
        #expect(node.members(outside: .init(keys: ["a", "c"], prefixes: ["h:"])) == .empty)
        #expect(node.members(prefixed: "h:") == Self.member("b", .value("2")))
        #expect(node.members(prefixed: "c") == .empty)
    }

    @Test
    func `a record is made of members, and of nothing when it has none`() throws {
        #expect(Form.Node(record: []) == .empty)
        #expect(try Self.member("a", .empty).record() == Self.member("a", .empty))
        #expect(throws: Form.Error.shape(path: [], expected: "members")) { try Form.Node.value("1").record() }
        #expect(throws: Form.Error.shape(path: [], expected: "members")) { try Form.Node.values(["1", "2"]).record() }
    }
}
