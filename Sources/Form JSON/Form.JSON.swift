#if JSON
    public import Coder
    public import Form
    public import JSON

    extension Form {

        @frozen public struct JSON<Fields: Form.Coding> {
            public let fields: Fields

            @inlinable
            public init(_ fields: Fields) {
                self.fields = fields
            }
        }
    }

    extension Form.JSON: Sendable where Fields: Sendable {}

    extension Form.JSON: JSON::JSON.Coding {
        public typealias Input = JSON::JSON.Span.Stream
        public typealias Output = Fields.Output
        public typealias Buffer = [UInt8]
        public typealias Failure = JSON::JSON.Error

        public var shape: JSON::JSON.Shape { JSON::JSON.Shape(fields.shape) }

        public func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Fields.Output {
            try parse(json: try JSON::JSON.coder.parse(&input))
        }

        public func parse(json: JSON::JSON) throws(JSON::JSON.Error) -> Fields.Output {
            let shape = fields.shape
            var node = try Form.Node(json, as: shape, lists: .indexed)
            do throws(Form.Error) {
                return try fields.parse(&node)
            } catch {
                var other = try Form.Node(json, as: shape, lists: .repeated)
                guard let output = Self.output(fields, &other) else { throw JSON::JSON.Error(error) }
                return output
            }
        }

        public func serialize(_ output: borrowing Fields.Output, into buffer: inout [UInt8]) throws(JSON::JSON.Error) {
            JSON::JSON.Encode.encode(try json(output).value, into: &buffer)
        }

        public func json(_ output: borrowing Fields.Output) throws(JSON::JSON.Error) -> JSON::JSON {
            var node = Form.Node.empty
            do throws(Form.Error) {
                try fields.serialize(output, into: &node)
            } catch {
                throw JSON::JSON.Error(error)
            }
            return try node.json(as: fields.shape)
        }

        private static func output(_ fields: Fields, _ node: inout Form.Node) -> Fields.Output? {
            do throws(Form.Error) {
                return try fields.parse(&node)
            } catch {
                return nil
            }
        }
    }
#endif
