import Form

extension Form.Shape.Layout {

    func elements(of node: Form.Node) -> [Form.Node]? {
        switch self {
        case .indexed: return node == .empty ? [] : node.elements(from: 0)

        case .repeated:
            switch node {
            case .empty: return []
            case .value: return [node]
            case .values(let texts): return texts.map(Form.Node.value)
            case .members: return nil
            }

        case .numbered(let name):
            if node == .value("") { return [] }
            return (name.map { node[$0] } ?? node).elements(from: 1)

        case .joined(let separator):
            switch node {
            case .empty: return []
            case .value(let text): return text.split(separator: separator, omittingEmptySubsequences: false).map { .value(String($0)) }
            case .values, .members: return nil
            }
        }
    }
}
