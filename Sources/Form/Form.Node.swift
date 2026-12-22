internal import WHATWG_URL_Form_Encoding

extension Form {

    @frozen public enum Node: Hashable {
        case empty
        case value(Swift.String)
        case values([Swift.String])
        case members([Form.Node.Member])
    }
}

extension Form.Node {

    public init(_ pairs: [Form.Pair]) throws(Form.Error) {
        var node = Self.empty
        for pair in pairs {
            node = try node.inserting(pair.value, named: pair.name)
        }
        self = node
    }

    @usableFromInline
    init(encoded text: Swift.String) throws(Form.Error) {
        var node = Self.empty
        for (name, value) in WHATWG.Form_URL_Encoded.Pairs(text) {
            node = try node.inserting(value, named: name)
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

    public func members(prefixed prefix: Swift.String) -> Self {
        guard case .members(let members) = self else { return .empty }
        let named = members.compactMap { member -> Member? in
            guard member.key.count > prefix.count, member.key.hasPrefix(prefix) else { return nil }
            return Member(key: Swift.String(member.key.dropFirst(prefix.count)), node: member.node)
        }
        return named.isEmpty ? .empty : .members(named)
    }
}

extension Form.Node {

    static func path(_ name: Swift.String) -> [Swift.String]? {
        guard let open = name.firstIndex(of: "["), open != name.startIndex, name.last == "]" else { return nil }
        let inner = name[name.index(after: open)..<name.index(before: name.endIndex)]
        let segments = inner.split(separator: "][", omittingEmptySubsequences: false)
        guard segments.allSatisfy({ !$0.contains("[") && !$0.contains("]") }) else { return nil }
        return [Swift.String(name[..<open])] + segments.map(Swift.String.init)
    }

    func inserting(_ value: Swift.String, named name: Swift.String) throws(Form.Error) -> Self {
        guard let path = Self.path(name) else { return try inserting(value, under: name, then: [], name: name) }
        return try inserting(value, at: path[...], name: name)
    }

    func inserting(_ value: Swift.String, at path: ArraySlice<Swift.String>, name: Swift.String) throws(Form.Error) -> Self {
        guard let key = path.first else {
            switch self {
            case .empty: return .value(value)
            case .value(let first): return .values([first, value])
            case .values(let values): return .values(values + [value])
            case .members: throw .repeated(name: name)
            }
        }
        return try inserting(value, under: key, then: path.dropFirst(), name: name)
    }

    func inserting(
        _ value: Swift.String,
        under key: Swift.String,
        then rest: ArraySlice<Swift.String>,
        name: Swift.String
    ) throws(Form.Error) -> Self {
        var members: [Member]
        switch self {
        case .empty: members = []
        case .members(let existing): members = existing
        case .value, .values: throw .repeated(name: name)
        }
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
        case .value(let value): if let name { [Form.Pair(name, value)] } else { [] }
        case .values(let values): if let name { values.map { Form.Pair(name, $0) } } else { [] }

        case .members(let members):
            members.flatMap { member in member.node.pairs(named: name.map { "\($0)[\(member.key)]" } ?? member.key) }
        }
    }
}
