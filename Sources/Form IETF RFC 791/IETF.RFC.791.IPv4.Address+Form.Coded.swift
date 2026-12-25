#if IETF_RFC_791
    public import Coder
    public import Form
    public import IETF_RFC_791

    extension IETF.RFC.`791`.IPv4.Address {

        @usableFromInline
        internal static func formValue(_ text: Swift::String) throws(Form.Error) -> IETF.RFC.`791`.IPv4.Address {
            do throws(IETF.RFC.`791`.IPv4.Address.Error) {
                return try IETF.RFC.`791`.IPv4.Address(text)
            } catch {
                throw .invalid(path: [], value: text, expected: "IPv4 address")
            }
        }

        @usableFromInline
        internal static func formText(_ value: IETF.RFC.`791`.IPv4.Address) -> Swift::String {
            value.description
        }
    }

    extension IETF.RFC.`791`.IPv4.Address: Form.Coded {

        @inlinable
        public static var fields: Map<Swift::String, IETF.RFC.`791`.IPv4.Address, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: { text throws(Form.Error) in try formValue(text) }, from: { formText($0) })
        }
    }
#endif
