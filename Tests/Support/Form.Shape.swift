import Form

extension Form.Shape {

    var named: [String: Form.Shape] {
        switch self {
        case .any, .scalar, .reference: [:]
        case .dictionary(let value): value.named
        case .array(let element, _): element.named
        case .optional(let wrapped), .removable(let wrapped): wrapped.named
        case .record(let members): members.reduce(into: [:]) { named, member in named.merge(member.shape.named) { first, _ in first } }
        case .named(let name, let shape): shape.named.merging([name: shape]) { _, outer in outer }
        }
    }

    func holds(_ node: Form.Node, among named: [String: Form.Shape]) -> Bool {
        switch self {
        case .any: true
        case .scalar(let kind): if case .value(let text) = node { kind.holds(text) } else { false }
        case .optional(let wrapped), .removable(let wrapped): node == .empty || node == .value("") || wrapped.holds(node, among: named)
        case .named(_, let shape): shape.holds(node, among: named)
        case .reference(let name): named[name]?.holds(node, among: named) ?? false
        case .array(let element, let layout): layout.elements(of: node)?.allSatisfy { element.holds($0, among: named) } ?? false

        case .dictionary(let value):
            switch node {
            case .empty: true
            case .members(let members): members.allSatisfy { value.holds($0.node, among: named) }
            case .value, .values: false
            }

        case .record(let members):
            switch node {
            case .empty, .members: members.allSatisfy { $0.holds(node, among: named) } && members.reach(node)
            case .value, .values: false
            }
        }
    }
}
