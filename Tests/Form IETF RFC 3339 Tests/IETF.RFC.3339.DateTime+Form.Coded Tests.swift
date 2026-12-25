#if IETF_RFC_3339
    import Coder
    import Form
    import Form_IETF_RFC_3339
    import IETF_RFC_3339
    import Testing

    @Suite struct `IETF.RFC.3339.DateTime+Form.Coded Tests` {

        @Test
        func `a date-time is read and written as its text`() throws {
            var node = Form.Node.value("2022-09-18T13:22:18.123Z")
            let value = try IETF.RFC.`3339`.DateTime.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`3339`.DateTime.fields.serialize(value, into: &written)
            #expect(written == .value("2022-09-18T13:22:18.123Z"))
        }

        @Test
        func `a text that is not a date-time is refused`() {
            var node = Form.Node.value("2023-01-02 02:14:27 +0000 UTC")
            #expect(throws: Form.Error.self) { try IETF.RFC.`3339`.DateTime.fields.parse(&node) }
        }
    }
#endif
