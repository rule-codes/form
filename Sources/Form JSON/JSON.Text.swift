#if JSON
    import Byte
    public import Coder
    public import Form
    public import JSON

    extension JSON::JSON {

        public struct Text<Value: JSON::JSON.Coded & Hashable & Sendable>: Hashable, Sendable {

            public var value: Value

            public init(_ value: Value) {
                self.value = value
            }
        }
    }

    extension JSON::JSON.Text: Form::Form.Coded {

        public static var fields: some Form::Form.Coding<Self> {
            Map.Coder(
                upstream: Swift.String.fields,
                forward: { (text: consuming Swift.String) throws(Form::Form.Error) in
                    let text = text
                    do throws(JSON::JSON.Error) {
                        return Self(try Value(jsonString: text))
                    } catch {
                        throw .invalid(path: [], value: text, expected: "\(Value.self)")
                    }
                },
                backward: { (text: borrowing Self) throws(Form::Form.Error) in
                    do throws(JSON::JSON.Error) {
                        let json = try Value.coder.json(text.value)
                        let bytes: [Byte] = JSON::JSON.Encode.encode(json.value, options: .init(escapeNonASCII: true))
                        return Swift.String(decoding: bytes, as: UTF8.self)
                    } catch {
                        throw .invalid(path: [], value: "\(Value.self)", expected: "a value that JSON can state")
                    }
                }
            )
        }
    }
#endif
