public import Coder

extension Form.Shape {

    public struct Trail {
        @usableFromInline internal var base = Coder.Trail()

        @inlinable
        public init() {}
    }
}

extension Form.Shape.Trail {

    @inlinable
    public mutating func record<Record>(
        _ record: Record.Type,
        named name: Swift.String,
        members: (inout Self) -> [Form.Shape.Member]
    ) -> Form.Shape {
        if let name = base.enter(ObjectIdentifier(record), named: name) { return .reference(name) }
        let shape = Form.Shape.record(members(&self))
        guard let name = base.leave(named: name) else { return shape }
        return .named(name, shape)
    }

    @inlinable
    public func identity(of name: Swift.String) -> ObjectIdentifier? {
        base.identity(of: name)
    }
}

extension Form.Shape.Trail: Sendable {}
