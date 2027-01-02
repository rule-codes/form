import Form

extension Form.Node {

    func elements(from first: Int) -> [Form.Node]? {
        guard case .members(let members) = self, members.indices.allSatisfy({ members[$0].key == "\(first + $0)" }) else { return nil }
        return members.map(\.node)
    }
}
