extension Swift.Array: Form.Coded where Element: Form.Coded {

    @inlinable
    public static var fields: Form.Array<Element.Fields> { Form.Array(Element.fields) }
}
