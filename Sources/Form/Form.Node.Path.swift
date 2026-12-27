extension Form.Node {
    @usableFromInline
    struct Path {
        @usableFromInline let head: Swift.String
        @usableFromInline let rest: [Swift.String]

        private init(head: Swift.String, rest: [Swift.String]) {
            self.head = head
            self.rest = rest
        }
    }
}

extension Form.Node.Path {
    @usableFromInline
    init?(_ name: Swift.String) {
        let bytes = name.utf8
        guard let open = bytes.firstIndex(of: UInt8(ascii: "[")), open != bytes.startIndex, bytes.last == UInt8(ascii: "]")
        else { return nil }
        var inner = bytes[open...].dropFirst().dropLast()
        var rest: [Swift.String] = []
        while let close = inner.firstIndex(of: UInt8(ascii: "]")) {
            let segment = inner[..<close]
            inner = inner[close...].dropFirst()
            guard inner.first == UInt8(ascii: "["), !segment.contains(UInt8(ascii: "[")) else { return nil }
            inner = inner.dropFirst()
            rest.append(Swift.String(decoding: segment, as: UTF8.self))
        }
        guard !inner.contains(UInt8(ascii: "[")) else { return nil }
        rest.append(Swift.String(decoding: inner, as: UTF8.self))
        self.init(head: Swift.String(decoding: bytes[..<open], as: UTF8.self), rest: rest)
    }

    init?(_ name: Swift.String, in notation: Form.Notation) {
        switch notation {
        case .bracketed: self.init(name)

        case .dotted:
            let bytes = name.utf8
            guard let dot = bytes.firstIndex(of: UInt8(ascii: ".")) else { return nil }
            let head = Swift.String(decoding: bytes[..<dot], as: UTF8.self)
            let rest = bytes[dot...].dropFirst()
                .split(separator: UInt8(ascii: "."), omittingEmptySubsequences: false)
                .map { Swift.String(decoding: $0, as: UTF8.self) }
            guard !head.isEmpty, !rest.contains("") else { return nil }
            self.init(head: head, rest: rest)
        }
    }
}
