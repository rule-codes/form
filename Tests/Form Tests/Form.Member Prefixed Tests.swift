import Form
import Testing

@Suite
struct `Prefixed Tests` {
    @Suite
    struct Unit {}
}

extension `Prefixed Tests`.Unit {
    static let message = Form.Record(
        Form.Member("subject", Form.Scalar<String>()),
        Form.Member(prefixed: "h:", Form.Dictionary(Form.Scalar<String>()), absent: [:])
    )

    @Test
    func `each entry is a member named with the prefix`() throws {
        #expect(try Self.message.text(("Hi", ["Reply-To": "a@example.com", "X-Tag": "b"])) == "subject=Hi&h%3AReply-To=a%40example.com&h%3AX-Tag=b")
    }

    @Test
    func `the members with the prefix read back as the entries`() throws {
        let read = try Self.message.parse([Form.Pair("h:X-Tag", "b"), Form.Pair("subject", "Hi"), Form.Pair("h:", "none"), Form.Pair("v:x", "c")])

        #expect(read.0 == "Hi")
        #expect(read.1 == ["X-Tag": "b"])
        #expect(try Self.message.parse([Form.Pair("subject", "Hi")]).1 == [:])
    }
}
