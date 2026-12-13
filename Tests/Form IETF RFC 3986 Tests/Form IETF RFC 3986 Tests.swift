#if IETF_RFC_3986 && Macros
    import Coder_Macros
    import Form
    import Form_IETF_RFC_3986
    import Form_Macros
    import IETF_RFC_3986
    import Testing

    enum `Form IETF RFC 3986 Tests` {}

    extension `Form IETF RFC 3986 Tests` {
        @Form
        struct Link: Equatable, Sendable {
            var target: IETF.RFC.`3986`.URI
        }

        @Suite
        struct Test {
            @Test
            func `a URI is written and read as its text`() throws {
                let link = Link(target: try IETF.RFC.`3986`.URI("https://example.com/done?session=1"))
                #expect(try Link.fields.pairs(link) == [Form.Pair("target", "https://example.com/done?session=1")])
                #expect(try Link.fields.parse(try Link.fields.pairs(link)) == link)
            }

            @Test
            func `a text that is no URI is refused`() {
                #expect(throws: Form.Error.self) { try Link.fields.parse("target=https%3A%2F%2Fexa%20mple.com") }
            }
        }
    }
#endif
