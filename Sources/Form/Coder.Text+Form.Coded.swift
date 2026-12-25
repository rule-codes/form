public import Coder

extension Coder.Text where Value: Form.Coded {

    @_disfavoredOverload
    @inlinable
    public init(text: Swift::String) {
        self.init(text) { (text: Swift::String) throws(Form.Error) in
            var node = Form.Node.value(text)
            return try Value.fields.parse(&node)
        }
    }

    @_disfavoredOverload
    @inlinable
    public init(_ value: Value) throws(Form.Error) {
        try self.init(value) { (value: Value) throws(Form.Error) in
            var node = Form.Node.empty
            try Value.fields.serialize(value, into: &node)
            guard case .value(let text) = node else { throw .shape(path: [], expected: "a value") }
            return text
        }
    }
}

extension Coder.Text: Form.Coded where Value: Form.Coded {

    @inlinable
    public static var fields: Map<Swift::String, Self, Form.Error>.Coder<Form.Scalar<Swift::String>> {
        Form.Scalar<Swift::String>()
            .map(
                to: { (text: Swift::String) throws(Form.Error) in Self(text: text) },
                from: { $0.text }
            )
    }
}
