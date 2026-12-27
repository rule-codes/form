#if XML
    public import Form
    public import XML

    extension XML.Coder where Output: Form.Coded & Sendable {

        public init(form _: Output.Type) {
            self.init(
                text: { (text: String) throws(XML.Error) in
                    var node = Form.Node.value(text)
                    do throws(Form.Error) {
                        return try Output.fields.parse(&node)
                    } catch {
                        throw .typeMismatch(expected: "\(Output.self)", got: text)
                    }
                },
                write: { (value: Output) throws(XML.Error) in
                    var node = Form.Node.empty
                    do throws(Form.Error) {
                        try Output.fields.serialize(value, into: &node)
                    } catch {
                        throw .typeMismatch(expected: "\(Output.self)", got: "a value that has no text")
                    }
                    guard case .value(let text) = node else { return "" }
                    return text
                }
            )
        }
    }
#endif
