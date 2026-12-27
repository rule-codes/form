#if Version
    public import Coder
    public import Form
    public import Version

    extension Version.Opaque: Form.Coded {

        @inlinable
        public static var fields: Map<String, Version.Opaque, Form.Error>.Coder<Form.Scalar<String>> {
            Form.Scalar<String>()
                .map(to: { Version.Opaque($0) }, from: { $0.value })
        }
    }
#endif
