#if IETF_RFC_5646
    import Form
    import Form_IETF_RFC_5646
    import IETF_RFC_5646
    import Testing

    @Suite
    struct `IETF.RFC.5646.Tag+Form.Coded Tests` {

        @Test(arguments: ["en", "pt-BR", "hy-Latn-IT-arevela", "zh-Hant-CN-x-private1-private2"])
        func `a language tag is read and written as a form value`(text: String) throws {
            var node = Form.Node.value(text)
            let tag = try IETF.RFC.`5646`.Tag.fields.parse(&node)
            var written = Form.Node.empty
            try IETF.RFC.`5646`.Tag.fields.serialize(tag, into: &written)

            #expect(tag.value == text)
            #expect(written == .value(text))
        }

        @Test
        func `a text that is no language tag is refused`() {
            var node = Form.Node.value("not a tag")
            #expect(throws: Form.Error.self) { try IETF.RFC.`5646`.Tag.fields.parse(&node) }
        }
    }
#endif
