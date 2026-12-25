#if IETF_RFC_6570
    public import Coder
    public import Form
    public import IETF_RFC_6570

    extension IETF.RFC.`6570`.Template {

        @usableFromInline
        internal static func formValue(_ text: Swift::String) throws(Form.Error) -> IETF.RFC.`6570`.Template {
            do throws(IETF.RFC.`6570`.Error) {
                return try IETF.RFC.`6570`.Template(text)
            } catch {
                throw .invalid(path: [], value: text, expected: "RFC 6570 URI template")
            }
        }

        @usableFromInline
        internal static func formText(_ value: IETF.RFC.`6570`.Template) -> Swift::String {
            value.value
        }
    }

    extension IETF.RFC.`6570`.Template: Form.Coded {

        @inlinable
        public static var fields: Map<Swift::String, IETF.RFC.`6570`.Template, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: { text throws(Form.Error) in try formValue(text) }, from: { formText($0) })
        }
    }
#endif
