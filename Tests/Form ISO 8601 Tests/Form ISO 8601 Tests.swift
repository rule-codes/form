#if ISO_8601 && Macros
    import Coder_Macros
    import Form
    import Form_ISO_8601
    import Form_Macros
    import ISO_8601_1
    import Testing

    enum `Form ISO 8601 Tests` {}

    extension `Form ISO 8601 Tests` {
        @Form
        struct Clip: Equatable, Sendable {
            var length: ISO.`8601`.`1`.Duration
        }

        @Suite
        struct Test {
            @Test
            func `a duration is written and read as its text`() throws {
                let clip = Clip(length: try ISO.`8601`.`1`.Duration("PT1H30M"))
                #expect(try Clip.fields.pairs(clip) == [Form.Pair("length", "PT1H30M")])
                #expect(try Clip.fields.parse("length=PT1H30M") == clip)
            }

            @Test
            func `a text that is no duration is refused`() {
                #expect(throws: Form.Error.self) { try Clip.fields.parse("length=90") }
            }
        }
    }
#endif
