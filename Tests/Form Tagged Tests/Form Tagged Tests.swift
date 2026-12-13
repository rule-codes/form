#if Tagged && Macros
    import Coder_Macros
    import Form
    import Form_Macros
    import Form_Tagged
    import Tagged
    import Testing

    enum `Form Tagged Tests` {}

    extension `Form Tagged Tests` {
        @Form
        struct Retrieve: Equatable, Sendable {
            typealias ID = Tagged<Retrieve, String>

            var id: ID
            var ids: [ID]
        }

        @Suite
        struct `Tagged values` {
            @Test
            func `a tagged value is written and read as its underlying value`() throws {
                let value = Retrieve(id: Retrieve.ID("cs_test_1"), ids: [Retrieve.ID("cs_test_2")])
                let pairs = [Form.Pair("id", "cs_test_1"), Form.Pair("ids[0]", "cs_test_2")]
                #expect(try Retrieve.fields.pairs(value) == pairs)
                #expect(try Retrieve.fields.parse(pairs) == value)
            }
        }
    }
#endif
