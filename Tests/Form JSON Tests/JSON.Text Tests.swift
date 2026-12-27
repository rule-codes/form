#if JSON
    import Coder
    import Form
    import Form_JSON
    import JSON
    import Testing

    @Suite
    struct `JSON.Text Tests` {

        struct Mute: JSON.Coded, Hashable {

            static var coder: some JSON.Coding<Self> {
                JSON.String().map(to: { _ in Mute() }, from: { (_: Mute) throws(JSON.Error) -> String in throw .unknown })
            }
        }

        @Test
        func `a value stands in a field as its JSON in ASCII alone and reads back`() throws {
            let given = JSON.Text(["path": "/é, \u{7F}\u{1F600}"])
            var node = Form.Node.empty
            try JSON.Text<[String: String]>.fields.serialize(given, into: &node)

            #expect(node == .value(#"{"path":"/\u00e9, \u007f\ud83d\ude00"}"#))
            #expect(try JSON.Text<[String: String]>.fields.parse(&node) == given)
        }

        @Test(arguments: ["", "{", #"{"path":1}"#])
        func `a text that is not the JSON of the value is refused`(text: String) {
            var node = Form.Node.value(text)
            #expect(throws: Form.Error.invalid(path: [], value: text, expected: "Dictionary<String, String>")) {
                try JSON.Text<[String: String]>.fields.parse(&node)
            }
        }

        @Test
        func `a value its coder refuses is not written`() {
            var node = Form.Node.empty
            #expect(throws: Form.Error.invalid(path: [], value: "Mute", expected: "a value that JSON can state")) {
                try JSON.Text<Mute>.fields.serialize(.init(Mute()), into: &node)
            }
            #expect(node == .empty)
        }
    }
#endif
