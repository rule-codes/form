#if ISO_4217
    public import Coder
    public import Form
    public import ISO_4217

    extension ISO.`4217`.Code: Form.Coded {

        @inlinable
        public static var fields: Map<String, ISO.`4217`.Code, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(ISO.`4217`.Code.Error) {
                            return try ISO.`4217`.Code(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "ISO 4217 currency code")
                        }
                    },
                    from: { $0.value }
                )
        }
    }
#endif
