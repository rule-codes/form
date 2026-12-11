#if IETF_RFC_3986
    public import Coder
    public import Form
    public import IETF_RFC_3986

    extension IETF.RFC.`3986`.URI: Form.Coded {

        @inlinable
        public static var fields: Map<String, IETF.RFC.`3986`.URI, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(IETF.RFC.`3986`.Error) {
                            return try IETF.RFC.`3986`.URI(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "RFC 3986 URI")
                        }
                    },
                    from: { $0.value }
                )
        }
    }
#endif
