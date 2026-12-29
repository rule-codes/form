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

        public var shape: JSON::JSON.Shape {
            var trail = JSON::JSON.Shape.Trail()
            return shape(in: &trail)
        }

        public func shape(in trail: inout JSON::JSON.Shape.Trail) -> JSON::JSON.Shape {
            var form = Form.Shape.Trail()
            let shape = fields.shape(in: &form)
            return JSON::JSON.Shape(shape) { name in
                guard let identity = form.identity(of: name) else { return name }
                return trail.name(name, for: identity)
            }
        }

        public func parse(_ input: inout JSON::JSON.Span.Stream) throws(JSON::JSON.Error) -> Fields.Output {
            try parse(json: try JSON::JSON.coder.parse(&input))
        }

        public func parse(json: JSON::JSON) throws(JSON::JSON.Error) -> Fields.Output {
            let shape = fields.shape
            let node = try Form.Node(json, as: shape, lists: .indexed, definitions: shape.definitions)
            do throws(Form.Error) {
                return try fields.parse(node: node)
            } catch {
                let other = try Form.Node(json, as: shape, lists: .repeated, definitions: shape.definitions)
                guard let output = Self.output(fields, other) else { throw JSON::JSON.Error(error) }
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
            let shape = fields.shape
            return try node.json(as: shape, definitions: shape.definitions)
        }

        private static func output(_ fields: Fields, _ node: Form.Node) -> Fields.Output? {
            do throws(Form.Error) {
                return try fields.parse(node: node)
            } catch {
                return nil
            }
        }
    }

    extension Form.JSON: Swift.Equatable where Fields: Swift.Equatable {}
    extension Form.JSON: Swift.Hashable where Fields: Swift.Hashable {}
#endif
