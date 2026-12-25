#if IETF_RFC_3339
    public import Coder
    public import Form
    public import IETF_RFC_3339

    extension IETF.RFC.`3339`.DateTime {

        @usableFromInline
        internal static func formValue(_ text: Swift::String) throws(Form.Error) -> IETF.RFC.`3339`.DateTime {
            do throws(IETF.RFC.`3339`.DateTime.Error) {
                return try IETF.RFC.`3339`.DateTime(text)
            } catch {
                throw .invalid(path: [], value: text, expected: "RFC 3339 date-time")
            }
        }

        @usableFromInline
        internal static func formText(_ value: IETF.RFC.`3339`.DateTime) -> Swift::String {
            value.rawValue
        }
    }

    extension IETF.RFC.`3339`.DateTime: Form.Coded {

        @inlinable
        public static var fields: Map<Swift::String, IETF.RFC.`3339`.DateTime, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: { text throws(Form.Error) in try formValue(text) }, from: { formText($0) })
        }
    }
#endif
