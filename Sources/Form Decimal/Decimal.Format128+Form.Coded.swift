#if Decimal
    public import Coder
    public import Form
    public import Decimal

    extension Decimal::Decimal.Format128 {

        @usableFromInline
        internal static func formValue(_ text: Swift::String) throws(Form.Error) -> Decimal::Decimal.Format128 {
            do throws(Decimal::Decimal.Error) {
                let value = try Decimal::Decimal.Format128.text(text.utf8Span.span)
                guard value.isFinite else { throw .syntax(offset: 0) }
                return value
            } catch {
                throw .invalid(path: [], value: text, expected: "decimal number")
            }
        }

        @usableFromInline
        internal static func formText(_ value: Decimal::Decimal.Format128) -> Swift::String {
            var bytes: [UInt8] = []
            value.text.render(appending: &bytes)
            return Swift::String(decoding: bytes, as: UTF8.self)
        }
    }

    extension Decimal::Decimal.Format128: Form.Coded {

        @inlinable
        public static var fields: Map<Swift::String, Decimal::Decimal.Format128, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: { text throws(Form.Error) in try formValue(text) }, from: { formText($0) })
        }
    }
#endif
