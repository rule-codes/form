#if Decimal
    import Coder
    import Decimal
    import Form
    import Form_Decimal
    import Testing

    @Suite struct `Decimal.Format128+Form.Coded Tests` {

        @Test
        func `a decimal number is read and written as its text`() throws {
            var node = Form.Node.value("-10.250")
            let value = try Decimal::Decimal.Format128.fields.parse(&node)
            var written = Form.Node.empty
            try Decimal::Decimal.Format128.fields.serialize(value, into: &written)
            #expect(written == .value("-10.250"))
        }

        @Test
        func `a text that is not a decimal number is refused`() {
            var node = Form.Node.value("ten")
            #expect(throws: Form.Error.self) { try Decimal::Decimal.Format128.fields.parse(&node) }
        }

        @Test(arguments: ["NaN", "Infinity", "-Infinity"])
        func `a decimal that is no finite number is refused`(text: String) {
            var node = Form.Node.value(text)
            #expect(throws: Form.Error.invalid(path: [], value: text, expected: "decimal number")) {
                try Decimal::Decimal.Format128.fields.parse(&node)
            }
        }
    }
#endif
