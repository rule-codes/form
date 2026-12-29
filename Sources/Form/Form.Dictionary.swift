public import Coder

extension Form {

    @frozen public struct Dictionary<Value: Form.Coding> {
        public let value: Value

        @inlinable
        public init(_ value: Value) {
            self.value = value
        }
    }
}

extension Form.Dictionary: Sendable where Value: Sendable {}

extension Form.Dictionary: Form.Coding {
    public typealias Input = Form.Node
    public typealias Output = [Swift.String: Value.Output]
    public typealias Buffer = Form.Node
    public typealias Failure = Form.Error

    @inlinable
    public var shape: Form.Shape {
        var trail = Form.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape { .dictionary(value.shape(in: &trail)) }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> [Swift.String: Value.Output] {
        switch input {
        case .empty: return [:]
        case .value, .values: throw .shape(path: [], expected: "members")

        case .members(let members):
            var entries: [Swift.String: Value.Output] = [:]
            for member in members {
                guard !member.key.isEmpty, !entries.keys.contains(member.key) else {
                    throw .shape(path: [member.key], expected: "a key that is not empty and given once")
                }
                do throws(Form.Error) {
                    entries[member.key] = try value.parse(node: member.node)
                } catch {
                    throw error.within(member.key)
                }
            }
            return entries
        }
    }

    @inlinable
    public func serialize(_ output: borrowing [Swift.String: Value.Output], into buffer: inout Form.Node) throws(Form.Error) {
        let output = copy output
        var members: [Form.Node.Member] = []
        members.reserveCapacity(output.count)
        for key in output.keys {
            members.append(Form.Node.Member(key: key, node: .empty))
        }
        members.sort { $0.key.utf8.lexicographicallyPrecedes($1.key.utf8) }
        for index in members.indices {
            let key = members[index].key
            guard !key.isEmpty, !key.utf8.contains(UInt8(ascii: "[")), !key.utf8.contains(UInt8(ascii: "]")) else {
                throw .invalid(path: [], value: key, expected: "a key that is not empty and holds no bracket")
            }
            if let entry = output[key] {
                var node = Form.Node.empty
                do throws(Form.Error) {
                    try value.serialize(entry, into: &node)
                    if node == .empty { throw .shape(path: [], expected: "an entry that writes a pair") }
                } catch {
                    throw error.within(key)
                }
                members[index] = Form.Node.Member(key: key, node: node)
            }
        }
        buffer = members.isEmpty ? .empty : .members(members)
    }
}

extension Form.Dictionary: Swift.Equatable where Value: Swift.Equatable {}
extension Form.Dictionary: Swift.Hashable where Value: Swift.Hashable {}
