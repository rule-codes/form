public import Coder

extension Form {

    @frozen public struct Record<each Value: Form.Coding> {

        public let members: (repeat Form.Member<each Value>)

        @inlinable
        public init(_ members: repeat Form.Member<each Value>) {
            self.members = (repeat each members)
        }
    }
}

extension Form.Record: Sendable where repeat Form.Member<each Value>: Sendable {}

extension Form.Record: Form.Coding {
    public typealias Input = Form.Node
    public typealias Buffer = Form.Node
    public typealias Failure = Form.Error

    @inlinable
    public var shape: Form.Shape {
        var trail = Form.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape {
        var shapes: [Form.Shape.Member] = []
        shapes.reserveCapacity(count)
        repeat shapes.append((each members).shape(in: &trail))
        return .record(shapes)
    }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> Output {
        let node = try input.record()
        return (repeat try (each members).read(from: node))
    }

    @inlinable
    public func serialize(_ output: borrowing Output, into buffer: inout Form.Node) throws(Form.Error) {
        var written: [Form.Node.Member] = []
        written.reserveCapacity(count)
        repeat try (each members).write(each output, into: &written)
        buffer = Form.Node(record: written)
    }
}

extension Form.Record {

    @inlinable
    internal var count: Swift.Int {
        var count = 0
        func add<Item>(_: Form.Member<Item>) { count += 1 }
        repeat add(each members)
        return count
    }
}

extension Form.Record {
    public typealias Output = (repeat (each Value).Output)
}
