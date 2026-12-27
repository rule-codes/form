#if Version
    import Form
    import Form_Version
    import Testing
    import Version

    @Suite
    struct `Version.Opaque+Form.Coded Tests` {

        @Test(arguments: ["2.91.0", "v1.0-beta.3", "release/2026 04"])
        func `an upstream version is read and written as a form value`(text: String) throws {
            var node = Form.Node.value(text)
            let version = try Version.Opaque.fields.parse(&node)
            var written = Form.Node.empty
            try Version.Opaque.fields.serialize(version, into: &written)

            #expect(version == Version.Opaque(text))
            #expect(written == .value(text))
        }
    }
#endif
