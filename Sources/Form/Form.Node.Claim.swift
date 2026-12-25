extension Form.Node {

    @frozen public struct Claim: Sendable, Hashable {

        public let keys: [Swift.String]

        public let prefixes: [Swift.String]

        @inlinable
        public init(keys: [Swift.String], prefixes: [Swift.String] = []) {
            self.keys = keys
            self.prefixes = prefixes
        }
    }

    public func members(outside claim: Claim) -> Self {
        guard case .members(let members) = self else { return .empty }
        let others = members.filter { member in
            !claim.keys.contains(member.key) && !claim.prefixes.contains { member.key.utf8.starts(with: $0.utf8) }
        }
        return others.isEmpty ? .empty : .members(others)
    }
}
