#if ISO_8601
    public import Coder
    public import Form
    public import ISO_8601_1

    extension ISO.`8601`.`1`.Duration: Form.Coded {

        @inlinable
        public static var fields: Map<String, ISO.`8601`.`1`.Duration, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(ISO.`8601`.`1`.Duration.Parser.Error) {
                            return try ISO.`8601`.`1`.Duration(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "ISO 8601 duration")
                        }
                    },
                    from: { $0.description }
                )
        }
    }
#endif
