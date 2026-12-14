#if ISO_639 && Macros
    import Coder_Macros
    import Form
    import Form_ISO_639
    import Form_Macros
    import ISO_639
    import Testing

    enum `Form ISO 639 Tests` {}

    extension `Form ISO 639 Tests` {
        @Form
        struct Page: Equatable, Sendable {
            var language: ISO.`639`.Alpha2
        }

        @Suite
        struct Test {
            @Test
            func `a language is written and read as its code`() throws {
                let page = Page(language: try ISO.`639`.Alpha2("NL"))
                #expect(try Page.fields.pairs(page) == [Form.Pair("language", "nl")])
                #expect(try Page.fields.parse("language=nl") == page)
            }

            @Test
            func `a text that is no language code is refused`() {
                #expect(throws: Form.Error.self) { try Page.fields.parse("language=dutch") }
            }
        }
    }
#endif
