extension Form {

    @frozen public enum Error: Swift.Error, Sendable, Hashable {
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
        case .missing(let path): .missing(path: [key] + path)
        case .invalid(let path, let value, let expected): .invalid(path: [key] + path, value: value, expected: expected)
        case .shape(let path, let expected): .shape(path: [key] + path, expected: expected)
        case .repeated: self
        }
    }
}
