#if IETF_RFC_4291
    public import Coder
    public import Form
    public import IETF_RFC_4291
    import Byte

    extension IETF.RFC.`4291`.IPv6.Address {

        @usableFromInline
        internal static func formValue(_ text: Swift::String) throws(Form.Error) -> IETF.RFC.`4291`.IPv6.Address {
            do throws(IETF.RFC.`4291`.IPv6.Address.Error) {
                return try IETF.RFC.`4291`.IPv6.Address(ascii: text.utf8.map { Byte($0) })
            } catch {
                throw .invalid(path: [], value: text, expected: "IPv6 address")
            }
        }

        @usableFromInline
        internal static func formText(_ value: IETF.RFC.`4291`.IPv6.Address) -> Swift::String {
            value.description
        }
    }

    extension IETF.RFC.`4291`.IPv6.Address: Form.Coded {

        @inlinable
        public static var fields: Map<Swift::String, IETF.RFC.`4291`.IPv6.Address, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: { text throws(Form.Error) in try formValue(text) }, from: { formText($0) })
        }
    }
#endif
