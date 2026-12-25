#if IETF_RFC_6570
    import Coder
    import Form
    import Form_IETF_RFC_6570
    import IETF_RFC_6570
    import Testing

    @Suite struct `IETF.RFC.6570.Template+Form.Coded Tests` {

        @Test
        func `a URI template is read and written as its text`() throws {
            var node = Form.Node.value("https://a.example/{user}{?page,size}")
            let value = try IETF.RFC.`6570`.Template.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`6570`.Template.fields.serialize(value, into: &written)
            #expect(written == .value("https://a.example/{user}{?page,size}"))
        }

        @Test
        func `a text that is not a URI template is refused`() {
            var node = Form.Node.value("{user")
            #expect(throws: Form.Error.self) { try IETF.RFC.`6570`.Template.fields.parse(&node) }
        }
    }
#endif
