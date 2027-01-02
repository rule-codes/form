public import Coder

extension Form {

    @frozen public struct Member<Value: Form.Coding> {
        public let key: Swift.String
        public let value: Value
        public let absent: Value.Output?
        public let prefixed: Swift.Bool
        public let others: Form.Node.Claim?
        public let omits: (@Sendable (Value.Output) -> Swift.Bool)?
        public private(set) var also: [Swift.String] = []

        @inlinable
        public init(_ key: Swift.String, _ value: Value, absent: Value.Output? = nil) {
            self.key = key
            self.value = value
            self.absent = absent
            self.prefixed = false
            self.others = nil
            self.omits = nil
        }

        @inlinable
        public init(_ key: Swift.String, _ value: Value, absent: Value.Output, omitted: Form.Absent)
        where Value.Output: Swift.Equatable & Swift.Sendable {
            self.key = key
            self.value = value
            self.absent = absent
            self.prefixed = false
            self.others = nil
            if omitted == .omitted {
                let equal: @Sendable (Value.Output) -> Swift.Bool = { output in output == absent }
                self.omits = equal
            } else {
                self.omits = nil
            }
        }

        @inlinable
        public init(prefixed prefix: Swift.String, _ value: Value, absent: Value.Output? = nil) {
            self.key = prefix
            self.value = value
            self.absent = absent
            self.prefixed = true
            self.others = nil
            self.omits = nil
        }

        @inlinable
        public init(others claimed: Form.Node.Claim, _ value: Value, absent: Value.Output? = nil) {
            self.key = ""
            self.value = value
            self.absent = absent
            self.prefixed = true
            self.others = claimed
            self.omits = nil
        }
    }
}

extension Form.Member: Sendable where Value: Sendable, Value.Output: Sendable {}

extension Form.Member {

    public func reading(also keys: [Swift.String]) -> Self {
        var member = self
        member.also = keys
        return member
    }

    @inlinable
    internal func found(in node: Form.Node) throws(Form.Error) -> (key: Swift.String, node: Form.Node) {
        var found = (key: key, node: place.read(from: node))
        for key in also {
            let other = Form.Node.Place.named(key).read(from: node)
            guard other != .empty else { continue }
            guard found.node == .empty else { throw .repeated(name: key) }
            found = (key, other)
        }
        return found
    }

    @inlinable
    public var place: Form.Node.Place {
        others.map(Form.Node.Place.others) ?? (prefixed ? .prefixed(key) : .named(key))
    }

    @inlinable
    public var shape: Form.Shape.Member {
        var trail = Form.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape.Member {
        let shape = value.shape(in: &trail)
        let isOptional = if case .optional = shape { true } else { false }
        return Form.Shape.Member(place, shape, isRequired: absent == nil && !isOptional)
    }

    @inlinable
    public func read(from node: Form.Node) throws(Form.Error) -> Value.Output {
        let (key, child) = try found(in: node)
        if child == .empty, let absent { return absent }
        do throws(Form.Error) {
            return try value.parse(node: child)
        } catch {
            throw located(error, under: key)
        }
    }

    @inlinable
    internal func located(_ error: Form.Error) -> Form.Error { located(error, under: key) }

    @inlinable
    internal func located(_ error: Form.Error, under key: Swift.String) -> Form.Error {
        guard !prefixed else { return error.prefixed(by: key) }
        guard let path = Form.Node.Path(key) else { return error.within(key) }
        return path.rest.reversed().reduce(error) { $0.within($1) }.within(path.head)
    }

    @inlinable
    public func write(_ output: borrowing Value.Output, into members: inout [Form.Node.Member]) throws(Form.Error) {
        if let omits, omits(copy output) { return }
        var child = Form.Node.empty
        do throws(Form.Error) {
            try value.serialize(output, into: &child)
        } catch {
            throw located(error)
        }
        guard child != .empty else {
            guard let absent else { return }
            var other = Form.Node.empty
            do throws(Form.Error) {
                try value.serialize(absent, into: &other)
            } catch {
                throw located(error)
            }
            guard other == .empty else {
                throw located(.shape(path: [], expected: "a value that writes a pair, since none reads as the absent value"))
            }
            return
        }
        try place.write(child, into: &members)
    }
}
