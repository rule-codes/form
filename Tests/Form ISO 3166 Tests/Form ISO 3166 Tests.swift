#if ISO_3166 && Macros
    import Coder_Macros
    import Form
    import Form_ISO_3166
    import Form_Macros
    import ISO_3166_2
    import Testing

    enum `Form ISO 3166 Tests` {}

    extension `Form ISO 3166 Tests` {
        @Form
        struct Page: Equatable, Sendable {
            var country: ISO.`3166`.`2`.Territory
        }

        @Suite
        struct Test {
            @Test
            func `a country is written and read as its code`() throws {
                let page = Page(country: try ISO.`3166`.`2`.Territory("NL"))
                #expect(try Page.fields.pairs(page) == [Form.Pair("country", "nl")])
                #expect(try Page.fields.parse("country=nl") == page)
            }

            @Test
            func `a text that is no country code is refused`() {
                #expect(throws: Form.Error.self) { try Page.fields.parse("country=holland") }
            }
        }
    }
#endif
