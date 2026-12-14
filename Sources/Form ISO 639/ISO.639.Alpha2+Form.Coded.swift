#if ISO_639
    public import Coder
    public import Form
    public import ISO_639

    extension ISO.`639`.Alpha2: Form.Coded {

        @inlinable
        public static var fields: Map<String, ISO.`639`.Alpha2, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(ISO.`639`.Alpha2.Error) {
                            return try ISO.`639`.Alpha2(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "ISO 639-1 language code")
                        }
                    },
                    from: { $0.value }
                )
        }
    }
#endif
