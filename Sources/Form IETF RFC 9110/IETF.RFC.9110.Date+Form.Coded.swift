#if IETF_RFC_9110
    public import Coder
    public import Form
    public import IETF_RFC_9110

    extension IETF.RFC.`9110`.Date {

        @usableFromInline
        internal static func formValue(_ text: Swift::String) throws(Form.Error) -> IETF.RFC.`9110`.Date {
            do throws(IETF.RFC.`9110`.Date.Error) {
                return try IETF.RFC.`9110`.Date(text)
            } catch {
                throw .invalid(path: [], value: text, expected: "RFC 9110 HTTP-date")
            }
        }

        @usableFromInline
        internal static func formText(_ value: IETF.RFC.`9110`.Date) -> Swift::String {
            value.description
        }
    }

    extension IETF.RFC.`9110`.Date: Form.Coded {

        @inlinable
        public static var fields: Map<Swift::String, IETF.RFC.`9110`.Date, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: { text throws(Form.Error) in try formValue(text) }, from: { formText($0) })
        }
    }
#endif
