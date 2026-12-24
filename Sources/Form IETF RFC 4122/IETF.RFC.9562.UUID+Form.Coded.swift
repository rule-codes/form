#if IETF_RFC_9562
    public import Coder
    public import Form
    public import IETF_RFC_9562

    extension IETF.RFC.`9562`.UUID: Form.Coded {
        @inlinable
        public static var fields: Map<String, IETF.RFC.`9562`.UUID, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>().map(
                to: { text throws(Form.Error) in
                    do throws(IETF.RFC.`9562`.UUID.Error) { return try IETF.RFC.`9562`.UUID(text) } catch { throw .invalid(path: [], value: text, expected: "RFC 4122 UUID") }
                },
                from: { String($0) }
            )
        }
    }
#endif
