#if XML
    import Form
    import Form_XML
    import Testing
    import XML

    @Suite struct `XML.Coder where Output is Form.Coded & Sendable Tests` {
        @Test func `reads the element's text as the form codes it`() throws(XML.Error) {
            let coder = XML.Coder(form: Int.self)
            #expect(try coder.read(coder.element(42, as: XML.Tag("count"))) == 42)
        }

        @Test func `refuses a text the form does not take`() throws(XML.Error) {
            let element = try XML.Coder(form: String.self).element("many", as: XML.Tag("count"))
            #expect(throws: XML.Error.self) { try XML.Coder(form: Int.self).read(element) }
        }
    }
#endif
