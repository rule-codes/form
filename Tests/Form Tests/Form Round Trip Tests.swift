import Form
import Testing

@Suite
struct `Form Round Trip Tests` {
    @Test
    func `a value alone at the root has no name and is refused`() {
        #expect(throws: Form.Error.self) { try String.fields.text("abc") }
        #expect(throws: Form.Error.self) { try Form.Repeated(Form.Scalar<Int>()).pairs([1, 2]) }
        #expect(throws: Form.Error.self) { try Form.Optional(Form.Scalar<Int>(), nulls: .written).pairs(nil) }
    }

    @Test
    func `a repeated name is reported as it was written`() {
        let record = Form.Record(Form.Member("a", Form.Dictionary(Form.Dictionary(Form.Scalar<Int>()))))

        #expect(throws: Form.Error.repeated(name: "a[b][c]")) { try record.parse("a[b][c]=1&a[b][c]=2") }
    }

    @Test
    func `an array and a dictionary of coded values are coded by their own type`() throws {
        let record = Form.Record(Form.Member("x", [String: [Int]].fields))

        #expect(try record.pairs((["k": [1, 2]])) == [Form.Pair("x[k][0]", "1"), Form.Pair("x[k][1]", "2")])
        #expect(try record.parse("x[k][0]=1&x[k][1]=2") == ["k": [1, 2]])
    }

    @Test
    func `a present value that writes no pair is refused`() {
        #expect(throws: Form.Error.self) { try Form.Record(Form.Member("x", Form.Array(Form.Array(Form.Scalar<Int>())))).pairs(([[1], [], [2]])) }
        #expect(throws: Form.Error.self) { try Form.Record(Form.Member("x", Form.Dictionary(Form.Array(Form.Scalar<Int>())))).pairs((["k": []])) }
        #expect(throws: Form.Error.self) { try Form.Record(Form.Member("x", Form.Optional(Form.Array(Form.Scalar<Int>())))).pairs(([])) }
        #expect(throws: Form.Error.self) { try Form.Record(Form.Member("x", Form.Array(Form.Scalar<String>()), absent: ["a"])).pairs(([])) }
    }

    @Test
    func `an empty value with nulls written is refused, since it reads as none`() {
        let record = Form.Record(Form.Member("note", Form.Optional(Form.Scalar<String>(), nulls: .written)))

        #expect(throws: Form.Error.self) { try record.pairs(("")) }
    }

    @Test
    func `a dictionary refuses an empty key`() {
        let record = Form.Record(Form.Member("m", Form.Dictionary(Form.Scalar<Int>())))

        #expect(throws: Form.Error.self) { try record.parse("m[]=1&m[]=2") }
        #expect(throws: Form.Error.self) { try record.parse("m[]=1") }
    }

    @Test
    func `a key with brackets is a nested path, read and written`() throws {
        let record = Form.Record(
            Form.Member("metadata[id]", Form.Scalar<Int>()),
            Form.Member("metadata[of]", Form.Scalar<Int>())
        )

        #expect(try record.pairs((7, 8)) == [Form.Pair("metadata[id]", "7"), Form.Pair("metadata[of]", "8")])
        #expect(try record.parse(record.text((7, 8))) == (7, 8))
        #expect(throws: Form.Error.missing(path: ["metadata", "of"])) { try record.parse("metadata[id]=7") }
    }

    @Test
    func `an error in a prefixed member names the written name`() {
        let record = Form.Record(Form.Member(prefixed: "meta_", Form.Dictionary(Form.Scalar<Int>())))

        #expect(throws: Form.Error.invalid(path: ["meta_a"], value: "x", expected: "Int")) { try record.parse("meta_a=x") }
        #expect(throws: Form.Error.repeated(name: "meta_a")) { try record.parse("meta_a=1&meta_a=2") }
        #expect(throws: Form.Error.invalid(path: ["meta_"], value: "a]", expected: "a key that is not empty and holds no bracket")) {
            try record.pairs((["a]": 1]))
        }
    }

    @Test
    func `two members that write one name are refused`() {
        let record = Form.Record(Form.Member("user_id", Form.Scalar<Int>()), Form.Member("user_id", Form.Scalar<Int>()))

        #expect(throws: Form.Error.repeated(name: "user_id")) { try record.pairs((1, 2)) }
    }

    @Test
    func `a name nested too deeply is refused and ends no process`() {
        let text = "a" + String(repeating: "[b]", count: 50_000) + "=1"

        #expect(throws: Form.Error.shape(path: ["a"], expected: "a name at most 32 levels deep")) {
            try Form.Record(Form.Member("a", Form.Optional(Form.Scalar<Int>()))).parse(text)
        }
    }

    @Test
    func `a key that begins with a combining mark keeps its prefix`() throws {
        let record = Form.Record(Form.Member(prefixed: "meta_", Form.Dictionary(Form.Scalar<Int>())))

        #expect(try record.parse("meta_%CC%81x=1") == ["\u{301}x": 1])
    }

    @Test(arguments: ["\u{301}x", "x\u{600}", "x]\u{301}"])
    func `brackets are found byte by byte beside combining marks`(key: String) throws {
        let record = Form.Record(Form.Member("m", Form.Dictionary(Form.Scalar<Int>())))

        if key.utf8.contains(UInt8(ascii: "]")) {
            #expect(throws: Form.Error.self) { try record.pairs(([key: 1])) }
        } else {
            #expect(try record.parse(record.text(([key: 1]))) == [key: 1])
        }
    }
}
