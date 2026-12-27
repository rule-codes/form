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
        guard let open = bytes.firstIndex(of: UInt8(ascii: "[")), open != bytes.startIndex else { return nil }
        var rest: [Swift.String] = []
        var start: Swift.String.Index?
        var index = open
        while index < bytes.endIndex {
            let next = bytes.index(after: index)
            switch (bytes[index], start) {
            case (UInt8(ascii: "["), nil): start = next

            case (UInt8(ascii: "]"), let first?):
                rest.append(Swift.String(decoding: bytes[first..<index], as: UTF8.self))
                start = nil

            case (UInt8(ascii: "["), _), (_, nil): return nil
            case (_, _): break
            }
            index = next
        }
        guard start == nil else { return nil }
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
