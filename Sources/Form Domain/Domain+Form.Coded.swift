#if Domain
    public import Coder
    public import Domain
    public import Form

    extension Domain: Form.Coded {

        @inlinable
        public static var fields: Map<String, Domain, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(
                    to: { text throws(Form.Error) in
                        do throws(Domain.Error) {
                            return try Domain(text)
                        } catch {
                            throw .invalid(path: [], value: text, expected: "domain name")
                        }
                    },
                    from: { $0.name }
                )
        }
    }
#endif
