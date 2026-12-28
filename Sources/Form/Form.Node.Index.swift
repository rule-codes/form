extension Form.Node {

    struct Index {
        private var positions: [Swift.String: Swift.Int] = [:]
        private var below: [Swift.Int: Self] = [:]
    }
}

extension Form.Node.Index {

    private static var scanned: Swift.Int { 8 }

    func position(of key: Swift.String, in members: [Form.Node.Member]) -> Swift.Int? {
        guard !key.isEmpty else { return nil }
        guard members.count > Self.scanned else { return members.firstIndex { $0.key == key } }
        return positions[key]
    }

    mutating func note(_ members: [Form.Node.Member]) {
        guard members.count > Self.scanned else { return }
        guard positions.isEmpty else {
            if let last = members.indices.last, !members[last].key.isEmpty { positions[members[last].key] = last }
            return
        }
        for (position, member) in members.enumerated() where !member.key.isEmpty {
            positions[member.key] = position
        }
    }

    mutating func take(at position: Swift.Int) -> Self {
        below.removeValue(forKey: position) ?? Self()
    }

    mutating func keep(_ index: Self, at position: Swift.Int) {
        guard !index.positions.isEmpty || !index.below.isEmpty else { return }
        below[position] = index
    }
}
