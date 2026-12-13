#if ISO_4217 && Macros
    import Coder_Macros
    import Form
    import Form_ISO_4217
    import Form_Macros
    import ISO_4217
    import Testing

    enum `Form ISO 4217 Tests` {}

    extension `Form ISO 4217 Tests` {
        @Form
        struct Price: Equatable, Sendable {
            var currency: ISO.`4217`.Code
        }

        @Suite
        struct Test {
            @Test
            func `a currency is written and read as its code`() throws {
                let price = Price(currency: try ISO.`4217`.Code("eur"))
                #expect(try Price.fields.pairs(price) == [Form.Pair("currency", "EUR")])
                #expect(try Price.fields.parse("currency=EUR") == price)
            }

            @Test
            func `a text that is no currency code is refused`() {
                #expect(throws: Form.Error.self) { try Price.fields.parse("currency=EURO") }
            }
        }
    }
#endif
