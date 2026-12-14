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
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> Output {
        switch input {
        case .value, .values: throw .shape(path: [], expected: "members")
        case .empty, .members: break
        }
        let node = input
        return (repeat try (each members).read(from: node))
    }

    @inlinable
    public func serialize(_ output: borrowing Output, into buffer: inout Form.Node) throws(Form.Error) {
        var written: [Form.Node.Member] = []
        repeat try (each members).write(each output, into: &written)
        buffer = written.isEmpty ? .empty : .members(written)
    }
}

extension Form.Record {
    public typealias Output = (repeat (each Value).Output)
}
