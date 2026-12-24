#if ISO_3166
    public import Coder
    public import Form
    public import ISO_3166_2

    extension ISO.`3166`.`2`.Territory: Form.Coded {

        @inlinable
        public static var fields: Map<String, ISO.`3166`.`2`.Territory, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(ISO.`3166`.`2`.Territory.Error) {
                            return try ISO.`3166`.`2`.Territory(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "ISO 3166 country or territory code")
                        }
                    },
                    from: { $0.value }
                )
        }
    }
#endif
