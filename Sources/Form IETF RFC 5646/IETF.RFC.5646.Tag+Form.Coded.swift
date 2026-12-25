#if IETF_RFC_5646
    public import Coder
    public import Form
    public import IETF_RFC_5646

    extension IETF.RFC.`5646`.Tag: Form.Coded {

        @inlinable
        public static var fields: Map<String, IETF.RFC.`5646`.Tag, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(IETF.RFC.`5646`.Error) {
                            return try IETF.RFC.`5646`.Tag(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "RFC 5646 language tag")
                        }
                    },
                    from: { $0.value }
                )
        }
    }
#endif
