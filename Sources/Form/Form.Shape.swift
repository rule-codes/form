extension Form {

    // UNFROZEN: a list of shapes, which gains a case with each new kind of coder
    public indirect enum Shape: Swift.Hashable, Swift.Sendable {
        case any
        case scalar(Form.Shape.Kind)
        case record([Form.Shape.Member])
        case dictionary(Form.Shape)
        case array(Form.Shape, Form.Shape.Layout)
        case optional(Form.Shape)
        case removable(Form.Shape)
        case named(Swift.String, Form.Shape)
        case reference(Swift.String)
    }
}

extension Form.Shape {

    @inlinable
    public var unnamed: Form.Shape {
        if case .named(_, let shape) = self { shape } else { self }
    }
}
