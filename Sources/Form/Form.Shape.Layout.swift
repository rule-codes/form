extension Form.Shape {

    // UNFROZEN: the ways a list is written, which gains a case with each new coder of lists
    public enum Layout: Swift.Hashable, Swift.Sendable {
        case indexed
        case repeated
        case numbered(under: Swift.String?)
        case joined(by: Swift.String)
    }
}
