import Form
import Testing

@Suite
struct `Form.Member Tests` {
    @Test
    func `a value equal to the absent value is written, or left out where the member says so`() throws {
        let written = Form.Record(Form.Member("a", Form.Scalar<Int>(), absent: 1, omitted: .written))
        let omitted = Form.Record(Form.Member("a", Form.Scalar<Int>(), absent: 1, omitted: .omitted))
        #expect(try written.pairs((1)) == [Form.Pair("a", "1")])
        #expect(try omitted.pairs((1)) == [])
        #expect(try omitted.pairs((2)) == [Form.Pair("a", "2")])
        #expect(try written.parse("") == 1)
        #expect(try omitted.parse("") == 1)
    }

    @Test
    func `an empty value is written as nothing where the absent value is as empty`() throws {
        let record = Form.Record(Form.Member("a", Form.Array(Form.Scalar<Int>()), absent: []))
        #expect(try record.pairs(([])) == [])
    }

    @Test
    func `two members share the members of one name, at any depth`() throws {
        let record = Form.Record(
            Form.Member("a[b][c]", Form.Scalar<Int>()),
            Form.Member("a[b][d]", Form.Scalar<Int>()),
            Form.Member("a[e]", Form.Scalar<Int>())
        )
        #expect(try record.pairs((1, 2, 3)) == [Form.Pair("a[b][c]", "1"), Form.Pair("a[b][d]", "2"), Form.Pair("a[e]", "3")])
        #expect(try record.parse("a[e]=3&a[b][d]=2&a[b][c]=1") == (1, 2, 3))
    }

    @Test
    func `a member whose name lies beneath the value of another is refused`() {
        let below = Form.Record(Form.Member("a", Form.Scalar<Int>()), Form.Member("a[b]", Form.Scalar<Int>()))
        let above = Form.Record(Form.Member("a[b]", Form.Scalar<Int>()), Form.Member("a", Form.Scalar<Int>()))
        #expect(throws: Form.Error.repeated(name: "a[b]")) { try below.pairs((1, 2)) }
        #expect(throws: Form.Error.repeated(name: "a")) { try above.pairs((1, 2)) }
    }

    @Test
    func `a member knows its place, and is required unless it has an absent value or is optional`() {
        let claim = Form.Node.Claim(keys: ["a"], prefixes: ["h:"])
        let texts = Form.Dictionary(Form.Scalar<String>())
        #expect(Form.Member("a", texts).shape == .init(.named("a"), .dictionary(.scalar(.text)), isRequired: true))
        #expect(Form.Member("a", texts, absent: [:]).shape == .init(.named("a"), .dictionary(.scalar(.text)), isRequired: false))
        #expect(Form.Member(prefixed: "h:", texts).shape == .init(.prefixed("h:"), .dictionary(.scalar(.text)), isRequired: true))
        #expect(Form.Member(others: claim, texts).shape == .init(.others(claim), .dictionary(.scalar(.text)), isRequired: true))
        #expect(Form.Member("a", Form.Optional(texts)).shape == .init(.named("a"), .optional(.dictionary(.scalar(.text))), isRequired: false))
    }

    @Test
    func `a record tells the shape of each member in its order`() {
        let record = Form.Record(Form.Member("a", Form.Scalar<Bool>()), Form.Member("b", Form.Scalar<Double>()), Form.Member("c", Form.Scalar<UInt32>()))
        #expect(
            record.shape
                == .record([
                    .init(.named("a"), .scalar(.boolean), isRequired: true),
                    .init(.named("b"), .scalar(.number), isRequired: true),
                    .init(.named("c"), .scalar(.integer), isRequired: true),
                ])
        )
    }

    @Test(
        arguments: [
            (Form.Shape.Kind(of: Int.self), .integer), (.init(of: Int32.self), .integer), (.init(of: Int64.self), .integer),
            (.init(of: UInt.self), .integer), (.init(of: UInt32.self), .integer), (.init(of: UInt64.self), .integer),
            (.init(of: Bool.self), .boolean), (.init(of: Double.self), .number), (.init(of: String.self), .text),
        ] as [(Form.Shape.Kind, Form.Shape.Kind)]
    )
    func `the kind of a value follows its type`(kind: Form.Shape.Kind, expected: Form.Shape.Kind) {
        #expect(kind == expected)
    }

    @Test
    func `a shape prefers the first type to take a name, and tells a second apart`() {
        var trail = Form.Shape.Trail()
        let first = trail.record(Int.self, named: "A") { trail in [.init(.named("x"), trail.record(Int.self, named: "A") { _ in [] }, isRequired: true)] }
        let second = trail.record(Bool.self, named: "A") { trail in [.init(.named("x"), trail.record(Bool.self, named: "A") { _ in [] }, isRequired: true)] }
        guard case .named(let one, _) = first, case .named(let other, _) = second else {
            Issue.record("a type that holds itself is named")
            return
        }
        #expect(one == "A")
        #expect(other != "A")
        #expect(trail.identity(of: one) == ObjectIdentifier(Int.self))
        #expect(trail.identity(of: other) == ObjectIdentifier(Bool.self))
    }
}
