extension Swift.Dictionary: Form.Coded where Key == Swift.String, Value: Form.Coded {

    @inlinable
    public static var fields: Form.Dictionary<Value.Fields> { Form.Dictionary(Value.fields) }
}
