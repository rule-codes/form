import Coder
import Form
import Testing

@Suite
struct `Form.Error Tests` {
    @Test
    func `an error inside a member names the member first`() {
        #expect(Form.Error.missing(path: ["b"]).within("a") == .missing(path: ["a", "b"]))
        #expect(Form.Error.invalid(path: [], value: "x", expected: "Int").within("a") == .invalid(path: ["a"], value: "x", expected: "Int"))
        #expect(Form.Error.shape(path: ["b", "c"], expected: "members").within("a") == .shape(path: ["a", "b", "c"], expected: "members"))
        #expect(Form.Error.repeated(name: "").within("a") == .repeated(name: "a"))
        #expect(Form.Error.repeated(name: "b").within("a") == .repeated(name: "a[b]"))
        #expect(Form.Error.repeated(name: "b[c]").within("a") == .repeated(name: "a[b][c]"))
    }

    @Test
    func `an error in a prefixed member begins with the prefix`() {
        let count = Form.Record(Form.Member(prefixed: "h:", Form.Scalar<Int>()))
        let lists = Form.Record(Form.Member(prefixed: "h:", Form.Dictionary(Form.Dictionary(Form.Scalar<Int>()))))
        #expect(throws: Form.Error.missing(path: ["h:"])) { try count.parse("a=1") }
        #expect(throws: Form.Error.shape(path: ["h:"], expected: "a value")) { try count.parse("h:a=1") }
        #expect(throws: Form.Error.shape(path: ["h:a"], expected: "members")) { try lists.parse("h:a=1") }
        #expect(throws: Form.Error.invalid(path: ["h:a", "b"], value: "x", expected: "Int")) { try lists.parse("h:a[b]=x") }
        #expect(throws: Form.Error.shape(path: ["h:"], expected: "members")) { try count.pairs((1)) }
    }

    @Test
    func `each coder says what it expected in place of what it was given`() {
        let array = Form.Record(Form.Member("a", Form.Array(Form.Scalar<Int>())))
        let dictionary = Form.Record(Form.Member("a", Form.Dictionary(Form.Scalar<Int>())))
        let entry = Form.Record(Form.Member("a", Form.Entry(Form.Scalar<Int>())))
        let numbered = Form.Record(Form.Member("a", Form.Numbered(Form.Scalar<Int>())))
        let named = Form.Record(Form.Member("a", Form.Numbered(Form.Scalar<Int>(), under: "member")))
        #expect(throws: Form.Error.shape(path: ["a"], expected: "elements")) { try array.parse("a=1") }
        #expect(throws: Form.Error.shape(path: ["a"], expected: "elements")) { try array.parse("a=1&a=2") }
        #expect(throws: Form.Error.shape(path: ["a"], expected: "members")) { try dictionary.parse("a=1") }
        #expect(throws: Form.Error.shape(path: ["a"], expected: "members")) { try entry.parse("a=1") }
        #expect(throws: Form.Error.shape(path: ["a"], expected: "elements numbered from 1")) { try numbered.parse("a=1") }
        #expect(throws: Form.Error.shape(path: ["a"], expected: "elements numbered from 1")) { try named.parse("a[member]=1") }
        #expect(throws: Form.Error.shape(path: ["a", "b"], expected: "a key that is not empty and given once")) {
            var node = Form.Node.members(["b", "b"].map { Form.Node.Member(key: $0, node: .value("1")) })
            do throws(Form.Error) { _ = try Form.Dictionary(Form.Scalar<Int>()).parse(&node) } catch { throw error.within("a") }
        }
    }

    @Test(arguments: ["-1", "2", "x"])
    func `an index that is no place in the list is refused`(index: String) {
        #expect(throws: Form.Error.shape(path: [index], expected: "an index below 2")) {
            try Form.Array(Form.Scalar<Int>()).parse("0=1&\(index)=2")
        }
    }

    @Test
    func `an index written two ways is refused, and an index beside a member without a name too`() {
        let array = Form.Array(Form.Scalar<Int>())
        #expect(throws: Form.Error.shape(path: ["00"], expected: "an index below 2")) { try array.parse("0=1&00=2") }
        #expect(throws: Form.Error.shape(path: [""], expected: "an index below 2")) { try array.parse("0=1&=2") }
    }

    @Test
    func `a value that writes no pair is refused at its place`() {
        let empty = Form.Array(Form.Scalar<Int>())
        #expect(throws: Form.Error.shape(path: ["1"], expected: "an element that writes a pair")) { try Form.Array(empty).pairs([[1], []]) }
        #expect(throws: Form.Error.shape(path: ["2"], expected: "an element that writes a pair")) { try Form.Numbered(empty).pairs([[1], []]) }
        #expect(throws: Form.Error.shape(path: ["k"], expected: "an entry that writes a pair")) { try Form.Dictionary(empty).pairs(["k": []]) }
        #expect(throws: Form.Error.shape(path: ["a"], expected: "a value for each element")) {
            try Form.Record(Form.Member("a", Form.Repeated(empty))).pairs(([[1]]))
        }
        #expect(throws: Form.Error.shape(path: [], expected: "a value")) { try Coder.Text<[Int]>([1]) }
    }

    @Test
    func `an absent value that cannot be written is refused at its member`() {
        let record = Form.Record(Form.Member("a", Form.Array(Form.Array(Form.Scalar<Int>())), absent: [[]]))
        #expect(throws: Form.Error.shape(path: ["a", "0"], expected: "an element that writes a pair")) { try record.pairs(([])) }
    }

    @Test
    func `an error at a nested name lists each part of the name`() {
        let record = Form.Record(Form.Member("a[b][c]", Form.Scalar<Int>()))
        #expect(throws: Form.Error.invalid(path: ["a", "b", "c"], value: "x", expected: "Int")) { try record.parse("a[b][c]=x") }
    }

    @Test
    func `a key given twice in numbered entries is refused by its key`() {
        let entries = Form.Numbered.entries(Form.Entry(Form.Scalar<Int>()))
        #expect(throws: Form.Error.repeated(name: "x")) { try entries.parse("1.key=x&1.value=1&2.key=x&2.value=2", in: .dotted) }
    }
}
