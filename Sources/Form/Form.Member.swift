public import Coder

extension Form {

    @frozen public struct Member<Value: Form.Coding> {
        public let key: Swift.String
        public let value: Value
        public let absent: Value.Output?

        @inlinable
        public init(_ key: Swift.String, _ value: Value, absent: Value.Output? = nil) {
            self.key = key
            self.value = value
            self.absent = absent
        }
    }
}

extension Form.Member: Sendable where Value: Sendable, Value.Output: Sendable {}

extension Form.Member {

    @inlinable
    internal func read(from node: Form.Node) throws(Form.Error) -> Value.Output {
        var child = node[key]
        if child == .empty, let absent { return absent }
        do throws(Form.Error) {
            return try value.parse(&child)
        } catch {
            throw error.within(key)
        }
    }

    @inlinable
    internal func write(_ output: borrowing Value.Output, into members: inout [Form.Node.Member]) throws(Form.Error) {
        var child = Form.Node.empty
        do throws(Form.Error) {
            try value.serialize(output, into: &child)
        } catch {
            throw error.within(key)
        }
        guard child != .empty else { return }
        members.append(Form.Node.Member(key: key, node: child))
    }
}
