public import Coder
public import WHATWG_URL_Form_Encoding

extension Form {

    public protocol Coding<Output>: Coder::Coding
    where
        Input == Form.Node,
        Buffer == Form.Node,
        Failure == Form.Error,
        Output: Copyable & Escapable
    {
        var shape: Form.Shape { get }

        func shape(in trail: inout Form.Shape.Trail) -> Form.Shape
    }
}

extension Form.Coding {

    @inlinable
    public var shape: Form.Shape { .any }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape { shape }
}

extension Form.Coding {

    @inlinable
    package func parse(node: consuming Form.Node) throws(Form.Error) -> Output {
        var node = node
        return try parse(&node)
    }
}

extension Form.Coding {

    @inlinable
    public func parse(_ pairs: [Form.Pair]) throws(Form.Error) -> Output {
        try parse(node: Form.Node(pairs))
    }

    @inlinable
    public func parse(_ text: Swift.String, in notation: Form.Notation = .bracketed) throws(Form.Error) -> Output {
        try parse(node: Form.Node(encoded: text, in: notation))
    }

    @inlinable
    public func pairs(_ output: Output) throws(Form.Error) -> [Form.Pair] {
        try node(writing: output).pairs
    }

    @inlinable
    public func text(_ output: Output, in notation: Form.Notation = .bracketed) throws(Form.Error) -> Swift.String {
        WHATWG.Form_URL_Encoded.serialize(try node(writing: output).pairs(in: notation) { ($0, $1) })
    }

    @inlinable
    internal func node(writing output: Output) throws(Form.Error) -> Form.Node {
        var node = Form.Node.empty
        try serialize(output, into: &node)
        switch node {
        case .value, .values: throw .shape(path: [], expected: "members, since a value alone has no name")

        case .empty, .members:
            guard node.nests(maximum: Form.Node.depth) else {
                throw .shape(path: [], expected: "names at most \(Form.Node.depth) levels deep")
            }
            return node
        }
    }
}
