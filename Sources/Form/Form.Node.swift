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

    public init(_ pairs: [Form.Pair], in notation: Form.Notation = .bracketed) throws(Form.Error) {
        var node = Self.empty
        var index = Index()
        for pair in pairs {
            try node.insert(pair.value, named: pair.name, in: notation, index: &index)
        }
        self = node
    }

    public init(encoded text: Swift.String, in notation: Form.Notation = .bracketed) throws(Form.Error) {
        var node = Self.empty
        var index = Index()
        for (name, value) in WHATWG.Form_URL_Encoded.Pairs(text) {
            try node.insert(value, named: name, in: notation, index: &index)
        }
        self = node
    }

    @inlinable
    public init(record members: [Member]) {
        self = members.isEmpty ? .empty : .members(members)
    }

    @inlinable
    public func record() throws(Form.Error) -> Self {
        switch self {
        case .value, .values: throw .shape(path: [], expected: "members")
        case .empty, .members: return self
        }
    }

    public var pairs: [Form.Pair] { pairs(in: .bracketed) }

    public func pairs(in notation: Form.Notation) -> [Form.Pair] {
        pairs(in: notation) { Form.Pair($0, $1) }
    }

    public subscript(key: Swift.String) -> Self {
        guard case .members(let members) = self else { return .empty }
        return members.first { $0.key == key }?.node ?? .empty
    }

    public func members(prefixed prefix: Swift.String) -> Self {
        guard case .members(let members) = self else { return .empty }
        let named = members.compactMap { member -> Member? in
            guard member.key.utf8.count > prefix.utf8.count, member.key.utf8.starts(with: prefix.utf8) else { return nil }
            let rest = member.key.utf8.dropFirst(prefix.utf8.count)
            return Member(key: Swift.String(decoding: rest, as: UTF8.self), node: member.node)
        }
        return named.isEmpty ? .empty : .members(named)
    }
}

extension Form.Node {

    @usableFromInline
    static var depth: Swift.Int { 32 }

    @usableFromInline
    func nests(maximum levels: Swift.Int) -> Swift.Bool {
        guard case .members(let members) = self else { return true }
        return levels > 0 && members.allSatisfy { $0.node.nests(maximum: levels - 1) }
    }

    private mutating func insert(
        _ value: Swift.String,
        named name: Swift.String,
        in notation: Form.Notation,
        index: inout Index
    ) throws(Form.Error) {
        guard let path = Path(name, in: notation) else {
            try insert(value, under: name, then: [], name: name, index: &index)
            return
        }
        guard path.rest.count < Self.depth else {
            throw .shape(path: [path.head], expected: "a name at most \(Self.depth) levels deep")
        }
        try insert(value, under: path.head, then: ArraySlice(path.rest), name: name, index: &index)
    }

    private mutating func insert(
        _ value: Swift.String,
        under key: Swift.String,
        then rest: ArraySlice<Swift.String>,
        name: Swift.String,
        index: inout Index
    ) throws(Form.Error) {
        var members: [Member]
        switch self {
        case .empty: members = []
        case .members(let existing): members = existing
        case .value, .values: throw .repeated(name: name)
        }
        self = .empty
        let position: Swift.Int
        if let existing = index.position(of: key, in: members) {
            position = existing
        } else {
            position = members.count
            members.append(Member(key: key, node: .empty))
            index.note(members)
        }
        var child = members[position].node
        members[position] = Member(key: key, node: .empty)
        if let next = rest.first {
            var below = index.take(at: position)
            try child.insert(value, under: next, then: rest.dropFirst(), name: name, index: &below)
            index.keep(below, at: position)
        } else {
            try child.append(value, name: name)
        }
        members[position] = Member(key: key, node: child)
        self = .members(members)
    }

    private mutating func append(_ value: Swift.String, name: Swift.String) throws(Form.Error) {
        switch self {
        case .empty: self = .value(value)
        case .value(let first): self = .values([first, value])

        case .values(var values):
            self = .empty
            values.append(value)
            self = .values(values)

        case .members: throw .repeated(name: name)
        }
    }

    @usableFromInline
    func pairs<Pair>(in notation: Form.Notation, _ make: (Swift.String, Swift.String) -> Pair) -> [Pair] {
        guard case .members = self else { return [] }
        var pairs: [Pair] = []
        pairs.reserveCapacity(leaves)
        append(to: &pairs, named: nil, in: notation, make)
        return pairs
    }

    private static var reserved: Swift.Int { 1 << 24 }

    private var leaves: Swift.Int {
        switch self {
        case .empty: 0
        case .value: 1
        case .values(let values): values.count
        case .members(let members): members.reduce(0) { Swift.min($0, Self.reserved) + Swift.min($1.node.leaves, Self.reserved) }
        }
    }

    private func append<Pair>(
        to pairs: inout [Pair],
        named name: Swift.String?,
        in notation: Form.Notation,
        _ make: (Swift.String, Swift.String) -> Pair
    ) {
        switch self {
        case .empty: break
        case .value(let value): if let name { pairs.append(make(name, value)) }
        case .values(let values): if let name { for value in values { pairs.append(make(name, value)) } }

        case .members(let members):
            for member in members {
                let nested = name.map { notation == .dotted ? "\($0).\(member.key)" : "\($0)[\(member.key)]" }
                member.node.append(to: &pairs, named: nested ?? member.key, in: notation, make)
            }
        }
    }
}
