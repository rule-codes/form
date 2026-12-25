public import Coder

extension Form {

    @frozen public struct Member<Value: Form.Coding> {
        public let key: Swift.String
        public let value: Value
        public let absent: Value.Output?
        public let prefixed: Swift.Bool
        public let others: Form.Node.Claim?
        public let omits: (@Sendable (Value.Output) -> Swift.Bool)?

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

    @inlinable
    public func read(from node: Form.Node) throws(Form.Error) -> Value.Output {
        var child = others.map(node.members(outside:)) ?? (prefixed ? node.members(prefixed: key) : lookup(in: node))
        if child == .empty, let absent { return absent }
        do throws(Form.Error) {
            return try value.parse(&child)
        } catch {
            throw located(error)
        }
    }

    @inlinable
    internal func lookup(in node: Form.Node) -> Form.Node {
        guard let path = Form.Node.path(key) else { return node[key] }
        return path.reduce(node) { $0[$1] }
    }

    @inlinable
    internal func located(_ error: Form.Error) -> Form.Error {
        guard !prefixed else { return error.prefixed(by: key) }
        guard let path = Form.Node.path(key) else { return error.within(key) }
        return path.reversed().reduce(error) { $0.within($1) }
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
        guard prefixed else {
            guard let path = Form.Node.path(key) else {
                try Form.Node.Member(key: key, node: child).append(to: &members, named: key)
                return
            }
            var nested = child
            for segment in path.dropFirst().reversed() {
                nested = .members([Form.Node.Member(key: segment, node: nested)])
            }
            try Form.Node.Member(key: path[0], node: nested).append(to: &members, named: key)
            return
        }
        guard case .members(let named) = child else { throw .shape(path: [key], expected: "members") }
        for member in named {
            try Form.Node.Member(key: key + member.key, node: member.node).append(to: &members, named: key + member.key)
        }
    }
}
