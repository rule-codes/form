public import Coder

extension Form {

    @frozen public struct Member<Value: Form.Coding> {
        public let key: Swift.String
        public let value: Value
        public let absent: Value.Output?
        public let prefixed: Swift.Bool
        public let omits: (@Sendable (Value.Output) -> Swift.Bool)?

        @inlinable
        public init(_ key: Swift.String, _ value: Value, absent: Value.Output? = nil) {
            self.key = key
            self.value = value
            self.absent = absent
            self.prefixed = false
            self.omits = nil
        }

        @inlinable
        public init(_ key: Swift.String, _ value: Value, absent: Value.Output, omitted: Form.Absent)
        where Value.Output: Swift.Equatable & Swift.Sendable {
            self.key = key
            self.value = value
            self.absent = absent
            self.prefixed = false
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
            self.omits = nil
        }
    }
}

extension Form.Member: Sendable where Value: Sendable, Value.Output: Sendable {}

extension Form.Member {

    @inlinable
    internal func read(from node: Form.Node) throws(Form.Error) -> Value.Output {
        var child = prefixed ? node.members(prefixed: key) : node[key]
        if child == .empty, let absent { return absent }
        do throws(Form.Error) {
            return try value.parse(&child)
        } catch {
            throw error.within(key)
        }
    }

    @inlinable
    internal func write(_ output: borrowing Value.Output, into members: inout [Form.Node.Member]) throws(Form.Error) {
        if let omits, omits(copy output) { return }
        var child = Form.Node.empty
        do throws(Form.Error) {
            try value.serialize(output, into: &child)
        } catch {
            throw error.within(key)
        }
        guard child != .empty else { return }
        guard prefixed else {
            members.append(Form.Node.Member(key: key, node: child))
            return
        }
        guard case .members(let named) = child else { throw .shape(path: [key], expected: "members") }
        for member in named {
            members.append(Form.Node.Member(key: key + member.key, node: member.node))
        }
    }
}
