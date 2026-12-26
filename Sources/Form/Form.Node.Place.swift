extension Form.Node {

    @frozen public enum Place: Swift.Hashable, Swift.Sendable {
        case named(Swift.String)
        case prefixed(Swift.String)
        case others(Form.Node.Claim)
    }
}

extension Form.Node.Place {

    @inlinable
    public func read(from node: Form.Node) -> Form.Node {
        switch self {
        case .others(let claim): return node.members(outside: claim)
        case .prefixed(let prefix): return node.members(prefixed: prefix)

        case .named(let key):
            guard let path = Form.Node.path(key) else { return node[key] }
            return path.reduce(node) { $0[$1] }
        }
    }

    @inlinable
    public func write(_ child: Form.Node, into members: inout [Form.Node.Member]) throws(Form.Error) {
        let prefix: Swift.String
        switch self {
        case .others: prefix = ""
        case .prefixed(let stated): prefix = stated

        case .named(let key):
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
        guard case .members(let named) = child else { throw .shape(path: [prefix], expected: "members") }
        for member in named {
            try Form.Node.Member(key: prefix + member.key, node: member.node).append(to: &members, named: prefix + member.key)
        }
    }
}
