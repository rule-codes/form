extension Form {

    @frozen public indirect enum Node: Sendable, Hashable {
        case empty
        case value(Swift.String)
        case members([Form.Node.Member])
    }
}

extension Form.Node {

    public init(_ pairs: [Form.Pair]) throws(Form.Error) {
        var node = Self.empty
        for pair in pairs {
            node = try node.inserting(pair.value, at: Self.path(pair.name)[...], name: pair.name)
        }
        self = node
    }

    public var pairs: [Form.Pair] {
        pairs(named: nil)
    }

    public subscript(key: Swift.String) -> Self {
        guard case .members(let members) = self else { return .empty }
        return members.first { $0.key == key }?.node ?? .empty
    }
}

extension Form.Node {

    static func path(_ name: Swift.String) -> [Swift.String] {
        guard let open = name.firstIndex(of: "["), open != name.startIndex, name.last == "]" else { return [name] }
        let inner = name[name.index(after: open)..<name.index(before: name.endIndex)]
        let segments = inner.split(separator: "][", omittingEmptySubsequences: false)
        guard segments.allSatisfy({ !$0.contains("[") && !$0.contains("]") }) else { return [name] }
        return [Swift.String(name[..<open])] + segments.map(Swift.String.init)
    }

    func inserting(_ value: Swift.String, at path: ArraySlice<Swift.String>, name: Swift.String) throws(Form.Error) -> Self {
        guard let key = path.first else {
            guard self == .empty else { throw .repeated(name: name) }
            return .value(value)
        }
        var members: [Member]
        switch self {
        case .empty: members = []
        case .members(let existing): members = existing
        case .value: throw .repeated(name: name)
        }
        let rest = path.dropFirst()
        guard !key.isEmpty, let index = members.firstIndex(where: { $0.key == key }) else {
            members.append(Member(key: key, node: try Self.empty.inserting(value, at: rest, name: name)))
            return .members(members)
        }
        members[index] = Member(key: key, node: try members[index].node.inserting(value, at: rest, name: name))
        return .members(members)
    }

    func pairs(named name: Swift.String?) -> [Form.Pair] {
        switch self {
        case .empty: []
        case .value(let value): name.map { [Form.Pair($0, value)] } ?? []

        case .members(let members):
            members.flatMap { member in member.node.pairs(named: name.map { "\($0)[\(member.key)]" } ?? member.key) }
        }
    }
}
