public import Coder
public import WHATWG_URL_Form_Encoding

extension Form {

    public protocol Coding<Output>: Coder::Coding
    where
        Input == Form.Node,
        Buffer == Form.Node,
        Failure == Form.Error,
        Output: Copyable & Escapable
    {}
}

extension Form.Coding {

    @inlinable
    public func parse(_ pairs: [Form.Pair]) throws(Form.Error) -> Output {
        var node = try Form.Node(pairs)
        return try parse(&node)
    }

    @inlinable
    public func parse(_ text: Swift.String) throws(Form.Error) -> Output {
        var node = try Form.Node(encoded: text)
        return try parse(&node)
    }

    @inlinable
    public func pairs(_ output: Output) throws(Form.Error) -> [Form.Pair] {
        var node = Form.Node.empty
        try serialize(output, into: &node)
        switch node {
        case .value, .values: throw .shape(path: [], expected: "members, since a value alone has no name")

        case .empty, .members:
            guard node.nests(maximum: Form.Node.depth) else {
                throw .shape(path: [], expected: "names at most \(Form.Node.depth) levels deep")
            }
            return node.pairs
        }
    }

    @inlinable
    public func text(_ output: Output) throws(Form.Error) -> Swift.String {
        WHATWG.Form_URL_Encoded.serialize(try pairs(output).map { ($0.name, $0.value) })
    }
}
