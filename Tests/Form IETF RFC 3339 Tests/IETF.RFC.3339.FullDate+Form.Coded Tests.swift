#if IETF_RFC_3339
    import Coder
    import Form
    import Form_IETF_RFC_3339
    import IETF_RFC_3339
    import Testing

    @Suite struct `IETF.RFC.3339.FullDate+Form.Coded Tests` {

        @Test
        func `a full-date is read and written as its text`() throws {
            var node = Form.Node.value("2025-07-01")
            let value = try IETF.RFC.`3339`.FullDate.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`3339`.FullDate.fields.serialize(value, into: &written)
            #expect(written == .value("2025-07-01"))
        }

        @Test
        func `a text that is not a full-date is refused`() {
            var node = Form.Node.value("2025-02-30")
            #expect(throws: Form.Error.self) { try IETF.RFC.`3339`.FullDate.fields.parse(&node) }
        }
    }
#endif
