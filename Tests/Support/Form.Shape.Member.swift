import Form

extension Form.Shape.Member {

    func holds(_ record: Form.Node, among named: [String: Form.Shape]) -> Bool {
        let child = place.read(from: record)
        return child == .empty && !isRequired || shape.holds(child, among: named)
    }

    func pairs(of record: Form.Node) -> [Form.Pair] {
        let child = place.read(from: record)
        guard child != .empty else { return [] }
        var members: [Form.Node.Member] = []
        do throws(Form.Error) {
            try place.write(child, into: &members)
        } catch {
            return []
        }
        return Form.Node(record: members).pairs
    }
}

extension [Form.Shape.Member] {

    func reach(_ record: Form.Node) -> Bool {
        let reached = Set(flatMap { $0.pairs(of: record) })
        return record.pairs.allSatisfy(reached.contains)
    }
}
