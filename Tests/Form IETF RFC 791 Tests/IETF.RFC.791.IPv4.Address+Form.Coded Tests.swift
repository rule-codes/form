#if IETF_RFC_791
    import Coder
    import Form
    import Form_IETF_RFC_791
    import IETF_RFC_791
    import Testing

    @Suite struct `IETF.RFC.791.IPv4.Address+Form.Coded Tests` {

        @Test
        func `an IPv4 address is read and written as its text`() throws {
            var node = Form.Node.value("8.8.8.8")
            let value = try IETF.RFC.`791`.IPv4.Address.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`791`.IPv4.Address.fields.serialize(value, into: &written)
            #expect(written == .value("8.8.8.8"))
        }

        @Test
        func `a text that is not an IPv4 address is refused`() {
            var node = Form.Node.value("8.8.8.256")
            #expect(throws: Form.Error.self) { try IETF.RFC.`791`.IPv4.Address.fields.parse(&node) }
        }
    }
#endif
