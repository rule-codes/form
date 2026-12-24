#if IETF_RFC_4122 && Macros
    import Coder_Macros
    import Form
    import Form_IETF_RFC_4122
    import Form_Macros
    import IETF_RFC_9562
    import Testing

    enum `Form IETF RFC 4122 Tests` {}

    extension `Form IETF RFC 4122 Tests` {
        @Form
        struct Gift: Equatable, Sendable {
            var id: IETF.RFC.`9562`.UUID
        }

        @Suite
        struct Test {
            @Test
            func `a UUID is written as its hyphenated text and read back`() throws {
                let gift = Gift(id: try IETF.RFC.`9562`.UUID("deadbeef-dead-beef-dead-beefdeadbeef"))
                #expect(try Gift.fields.pairs(gift) == [Form.Pair("id", "deadbeef-dead-beef-dead-beefdeadbeef")])
                #expect(try Gift.fields.parse(try Gift.fields.pairs(gift)) == gift)
            }

            @Test
            func `an uppercase UUID is read`() throws {
                let gift = try Gift.fields.parse("id=DEADBEEF-DEAD-BEEF-DEAD-BEEFDEADBEEF")
                #expect(gift == Gift(id: try IETF.RFC.`9562`.UUID("deadbeef-dead-beef-dead-beefdeadbeef")))
            }

            @Test
            func `a text that is no UUID is refused`() {
                #expect(throws: Form.Error.self) { try Gift.fields.parse("id=not-a-uuid") }
            }
        }
    }
#endif
