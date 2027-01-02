#if IETF_RFC_9110
    import Coder
    import Form
    import Form_IETF_RFC_9110
    import IETF_RFC_9110
    import Testing

    @Suite struct `IETF.RFC.9110.Date+Form.Coded Tests` {

        @Test
        func `an HTTP date is read and written as its text`() throws {
            var node = Form.Node.value("Fri, 17 Nov 2017 05:16:48 GMT")
            let value = try IETF.RFC.`9110`.Date.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`9110`.Date.fields.serialize(value, into: &written)
            #expect(written == .value("Fri, 17 Nov 2017 05:16:48 GMT"))
        }

        @Test
        func `a text that is not an HTTP date is refused`() {
            var node = Form.Node.value("2017-11-17T05:16:48Z")
            #expect(throws: Form.Error.self) { try IETF.RFC.`9110`.Date.fields.parse(&node) }
        }

        @Test
        func `a text that is not an HTTP date is kept where the text is asked for`() throws {
            var node = Form.Node.value("soon")
            let value = try Coder.Text<IETF.RFC.`9110`.Date>.fields.parse(&node)
            #expect(value.text == "soon")
            #expect(value.value == nil)
        }
    }
#endif
