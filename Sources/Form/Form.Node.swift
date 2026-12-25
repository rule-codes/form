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
        for pair in pairs {
            node = try node.inserting(pair.value, named: pair.name, in: notation)
        }
        self = node
    }

    public init(encoded text: Swift.String, in notation: Form.Notation = .bracketed) throws(Form.Error) {
        var node = Self.empty
        for (name, value) in WHATWG.Form_URL_Encoded.Pairs(text) {
            node = try node.inserting(value, named: name, in: notation)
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

    @usableFromInline
    static func path(_ name: Swift.String, in notation: Form.Notation) -> [Swift.String]? {
        guard notation == .dotted else { return path(name) }
        let parts = name.split(separator: ".", omittingEmptySubsequences: false).map(Swift.String.init)
        return parts.contains("") ? nil : parts
    }

    @usableFromInline
    static func path(_ name: Swift.String) -> [Swift.String]? {
        let bytes = name.utf8
        guard let open = bytes.firstIndex(of: UInt8(ascii: "[")), open != bytes.startIndex, bytes.last == UInt8(ascii: "]")
        else { return nil }
        var path = [Swift.String(decoding: bytes[..<open], as: UTF8.self)]
        var start = bytes.index(after: open)
        let end = bytes.index(before: bytes.endIndex)
        var index = start
        while index < end {
            switch bytes[index] {
            case UInt8(ascii: "["): return nil

            case UInt8(ascii: "]"):
                let next = bytes.index(after: index)
                guard next < end, bytes[next] == UInt8(ascii: "[") else { return nil }
                path.append(Swift.String(decoding: bytes[start..<index], as: UTF8.self))
                start = bytes.index(after: next)
                index = start

            default: index = bytes.index(after: index)
            }
        }
        path.append(Swift.String(decoding: bytes[start..<end], as: UTF8.self))
        return path
    }

    func inserting(_ value: Swift.String, named name: Swift.String, in notation: Form.Notation) throws(Form.Error) -> Self {
        guard let path = Self.path(name, in: notation) else { return try inserting(value, under: name, then: [], name: name) }
        guard path.count <= Self.depth else {
            throw .shape(path: [path[0]], expected: "a name at most \(Self.depth) levels deep")
        }
        return try inserting(value, at: ArraySlice(path), name: name)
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

    @usableFromInline
    func pairs<Pair>(in notation: Form.Notation, _ make: (Swift.String, Swift.String) -> Pair) -> [Pair] {
        guard case .members = self else { return [] }
        var pairs: [Pair] = []
        pairs.reserveCapacity(leaves)
        append(to: &pairs, named: nil, in: notation, make)
        return pairs
    }

    private var leaves: Swift.Int {
        switch self {
        case .empty: 0
        case .value: 1
        case .values(let values): values.count
        case .members(let members): members.reduce(0) { $0 + $1.node.leaves }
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
