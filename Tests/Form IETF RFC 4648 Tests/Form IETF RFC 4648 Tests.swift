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

        @Form
        struct Token: Equatable, Sendable {
            var token: IETF.RFC.`4648`.Base64.URL.Unpadded
        }

        @Suite
        struct Test {
            @Test
            func `unpadded base64url bytes are written without padding and read with or without it`() throws {
                let token = Token(token: .init(bytes: [0xFB, 0xFF].map { Byte(bitPattern: $0) }))
                #expect(try Token.fields.pairs(token) == [Form.Pair("token", "-_8")])
                #expect(try Token.fields.parse("token=-_8") == token)
                #expect(try Token.fields.parse("token=-_8%3D") == token)
                #expect(throws: Form.Error.invalid(path: ["token"], value: "+/8", expected: "base64url text")) {
                    try Token.fields.parse("token=%2B%2F8")
                }
            }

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
                #expect(throws: Form.Error.invalid(path: ["content"], value: "-_8=", expected: "padded Base64 text")) {
                    try File.fields.parse("content=-_8%3D&key=-_8%3D")
                }
                #expect(throws: Form.Error.invalid(path: ["key"], value: "+/8=", expected: "base64url text")) {
                    try File.fields.parse("content=%2B%2F8%3D&key=%2B%2F8%3D")
                }
            }
        }
    }
#endif
