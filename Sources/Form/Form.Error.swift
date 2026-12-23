extension Form {

    @frozen public enum Error: Swift.Error, Hashable {
        case missing(path: [Swift.String])
        case invalid(path: [Swift.String], value: Swift.String, expected: Swift.String)
        case shape(path: [Swift.String], expected: Swift.String)
        case repeated(name: Swift.String)
    }
}

extension Form.Error {

    @inlinable
    public func within(_ key: Swift.String) -> Self {
        switch self {
        case .missing(let path): .missing(path: Self.path(key, path))

        case .invalid(let path, let value, let expected):
            .invalid(path: Self.path(key, path), value: value, expected: expected)

        case .shape(let path, let expected): .shape(path: Self.path(key, path), expected: expected)

        case .repeated(let name): .repeated(name: Self.name(key, name))
        }
    }

    @inlinable
    func prefixed(by prefix: Swift.String) -> Self {
        switch self {
        case .missing(let path): .missing(path: Self.path(prefix: prefix, path))

        case .invalid(let path, let value, let expected):
            .invalid(path: Self.path(prefix: prefix, path), value: value, expected: expected)

        case .shape(let path, let expected): .shape(path: Self.path(prefix: prefix, path), expected: expected)

        case .repeated(let name): .repeated(name: prefix + name)
        }
    }

    @inlinable
    static func path(prefix: Swift.String, _ inner: [Swift.String]) -> [Swift.String] {
        guard let first = inner.first else { return [prefix] }
        var result = inner
        result[0] = prefix + first
        return result
    }

    @inlinable
    static func name(_ key: Swift.String, _ inner: Swift.String) -> Swift.String {
        guard !inner.isEmpty else { return key }
        guard let open = inner.utf8.firstIndex(of: UInt8(ascii: "[")) else { return "\(key)[\(inner)]" }
        let head = Swift.String(decoding: inner.utf8[..<open], as: UTF8.self)
        let tail = Swift.String(decoding: inner.utf8[open...], as: UTF8.self)
        return "\(key)[\(head)]\(tail)"
    }

    @inlinable
    static func path(_ key: Swift.String, _ outer: [Swift.String]) -> [Swift.String] {
        var result: [Swift.String] = []
        result.reserveCapacity(outer.count + 1)
        result.append(key)
        result.append(contentsOf: outer)
        return result
    }
}
