#if IETF_RFC_4291
    import Coder
    import Form
    import Form_IETF_RFC_4291
    import IETF_RFC_4291
    import Testing

    @Suite struct `IETF.RFC.4291.IPv6.Address+Form.Coded Tests` {

        @Test
        func `an IPv6 address is read and written as its text`() throws {
            var node = Form.Node.value("2001:db8::1")
            let value = try IETF.RFC.`4291`.IPv6.Address.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`4291`.IPv6.Address.fields.serialize(value, into: &written)
            #expect(written == .value("2001:db8::1"))
        }

        @Test
        func `a text that is not an IPv6 address is refused`() {
            var node = Form.Node.value("2001:db8")
            #expect(throws: Form.Error.self) { try IETF.RFC.`4291`.IPv6.Address.fields.parse(&node) }
        }
    }
#endif
