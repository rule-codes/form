public import Coder

extension Form {

    @frozen public struct Entry<Value: Form.Coding> {
        public let key: Swift.String
        public let name: Swift.String
        public let value: Value

        @inlinable
        public init(key: Swift.String = "key", value name: Swift.String = "value", _ value: Value) {
            self.key = key
            self.name = name
            self.value = value
        }
    }
}

extension Form.Entry: Sendable where Value: Sendable {}

extension Form.Entry: Form.Coding {
    public typealias Input = Form.Node
    public typealias Output = (key: Swift.String, value: Value.Output)
    public typealias Buffer = Form.Node
    public typealias Failure = Form.Error

    @inlinable
    public var shape: Form.Shape {
        var trail = Form.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape {
        .record([Form.Member(key, Swift.String.fields).shape(in: &trail), Form.Member(name, value).shape(in: &trail)])
    }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> Output {
        let node = try input.record()
        return (
            key: try Form.Member(key, Swift.String.fields).read(from: node),
            value: try Form.Member(name, value).read(from: node)
        )
    }

    @inlinable
    public func serialize(_ output: borrowing Output, into buffer: inout Form.Node) throws(Form.Error) {
        var members: [Form.Node.Member] = []
        try Form.Member(key, Swift.String.fields).write(output.key, into: &members)
        try Form.Member(name, value).write(output.value, into: &members)
        buffer = Form.Node(record: members)
    }
}

extension Form.Numbered {

    @inlinable
    public static func entries<Value>(
        _ entry: Form.Entry<Value>,
        under name: Swift.String? = nil
    ) -> Map<[Form.Entry<Value>.Output], [Swift.String: Value.Output], Form.Error>.Coder<Self>
    where Element == Form.Entry<Value> {
        Self(entry, under: name)
            .map(
                to: { entries throws(Form.Error) in
                    var values: [Swift.String: Value.Output] = [:]
                    for entry in entries where values.updateValue(entry.value, forKey: entry.key) != nil {
                        throw .repeated(name: entry.key)
                    }
                    return values
                },
                from: { values in values.sorted { $0.key < $1.key }.map { (key: $0.key, value: $0.value) } }
            )
    }
}

extension Form.Entry: Swift.Equatable where Value: Swift.Equatable {}
extension Form.Entry: Swift.Hashable where Value: Swift.Hashable {}
