#if IETF_RFC_3339
    import Coder
    import Form
    import Form_IETF_RFC_3339
    import IETF_RFC_3339
    import Testing

    @Suite struct `IETF.RFC.3339.FullTime+Form.Coded Tests` {

        @Test
        func `a full-time is read and written as its text`() throws {
            var node = Form.Node.value("12:30:00Z")
            let value = try IETF.RFC.`3339`.FullTime.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`3339`.FullTime.fields.serialize(value, into: &written)
            #expect(written == .value("12:30:00Z"))
        }

        @Test
        func `a text that is not a full-time is refused`() {
            var node = Form.Node.value("12:30")
            #expect(throws: Form.Error.self) { try IETF.RFC.`3339`.FullTime.fields.parse(&node) }
        }
    }
#endif
