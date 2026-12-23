extension Form.Node {

    @frozen public struct Member: Hashable {
        public let key: Swift.String
        public let node: Form.Node

        @inlinable
        public init(key: Swift.String, node: Form.Node) {
            self.key = key
            self.node = node
        }
    }
}

extension Form.Node.Member {

    @usableFromInline
    func append(to members: inout [Self], named name: Swift.String) throws(Form.Error) {
        guard let index = members.firstIndex(where: { $0.key == key }) else {
            members.append(self)
            return
        }
        guard case .members(var merged) = members[index].node, case .members(let added) = node else {
            throw .repeated(name: name)
        }
        for member in added {
            try member.append(to: &merged, named: name)
        }
        members[index] = Self(key: key, node: .members(merged))
    }
}
