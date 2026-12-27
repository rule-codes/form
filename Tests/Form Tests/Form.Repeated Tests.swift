import Form
import Testing

@Suite
struct `Repeated Tests` {
    @Suite
    struct Unit {}
}

extension `Repeated Tests`.Unit {
    static let tags = Form.Record(
        Form.Member("to", Form.Repeated(Form.Scalar<String>())),
        Form.Member("tag", Form.Repeated(Form.Scalar<String>()), absent: [])
    )

    @Test
    func `each element is the name given once more`() throws {
        #expect(try Self.tags.pairs((["a@example.com", "b@example.com"], ["x"])) == [Form.Pair("to", "a@example.com"), Form.Pair("to", "b@example.com"), Form.Pair("tag", "x")])
        #expect(try Self.tags.text((["a@example.com", "b@example.com"], [])) == "to=a%40example.com&to=b%40example.com")
    }

    @Test
    func `a name given once or more reads back as the same elements`() throws {
        let read = try Self.tags.parse([Form.Pair("to", "a"), Form.Pair("tag", "x"), Form.Pair("to", "b"), Form.Pair("tag", "y")])

        #expect(read.0 == ["a", "b"])
        #expect(read.1 == ["x", "y"])
        #expect(try Form.Repeated(Form.Scalar<String>()).parse("") == [])
        #expect(try Self.tags.parse([Form.Pair("to", "a")]).1 == [])
    }

    @Test
    func `a name with brackets is not a repeated value`() {
        #expect(throws: Form.Error.shape(path: ["to"], expected: "a value for each time the name is given")) {
            try Self.tags.parse([Form.Pair("to[0]", "a")])
        }
    }

    @Test
    func `a scalar given twice is still refused`() {
        let one = Form.Record(Form.Member("to", Form.Scalar<String>()))

        #expect(throws: Form.Error.repeated(name: "to")) {
            try one.parse([Form.Pair("to", "a"), Form.Pair("to", "b")])
        }
    }
}
