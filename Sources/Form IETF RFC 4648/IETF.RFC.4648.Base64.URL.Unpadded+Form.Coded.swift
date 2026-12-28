#if IETF_RFC_4648
    public import Coder
    public import Form
    public import IETF_RFC_4648

    extension IETF.RFC.`4648`.Base64.URL.Unpadded: Form.Coded {

        @inlinable
        public static var fields: Map<String, IETF.RFC.`4648`.Base64.URL.Unpadded, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(IETF.RFC.`4648`.Base64.URL.Unpadded.Error) {
                            return try IETF.RFC.`4648`.Base64.URL.Unpadded(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "base64url text")
                        }
                    },
                    from: { $0.text }
                )
        }
    }
#endif
