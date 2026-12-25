#if IETF_RFC_4648 && Macros
    import Binary
    import Coder_Macros
    import Form
    import Form_IETF_RFC_4648
    import Form_Macros
    import IETF_RFC_4648
    import Testing

    enum `Form IETF RFC 4648 Tests` {}

    extension `Form IETF RFC 4648 Tests` {
        @Form
        struct File: Equatable, Sendable {
            var content: IETF.RFC.`4648`.Base64.Bytes
            var key: IETF.RFC.`4648`.Base64.URL.Bytes
        }

        @Suite
        struct Test {
            @Test
            func `Base64 bytes are written and read as their text`() throws {
                let bytes = [0xFB, 0xFF].map { Byte(bitPattern: $0) }
                let file = File(content: .init(bytes: bytes), key: .init(bytes: bytes))
                let pairs = [Form.Pair("content", "+/8="), Form.Pair("key", "-_8=")]
                #expect(try File.fields.pairs(file) == pairs)
                #expect(try File.fields.parse(pairs) == file)
            }

            @Test
            func `a text of the wrong alphabet is refused`() {
                #expect(throws: Form.Error.self) { try File.fields.parse("content=-_8%3D&key=-_8%3D") }
            }
        }
    }
#endif
