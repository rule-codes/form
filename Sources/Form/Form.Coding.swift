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
        try parse(WHATWG.Form_URL_Encoded.parse(text).map { Form.Pair($0.0, $0.1) })
    }

    @inlinable
    public func pairs(_ output: Output) throws(Form.Error) -> [Form.Pair] {
        var node = Form.Node.empty
        try serialize(output, into: &node)
        return node.pairs
    }

    @inlinable
    public func text(_ output: Output) throws(Form.Error) -> Swift.String {
        WHATWG.Form_URL_Encoded.serialize(try pairs(output).map { ($0.name, $0.value) })
    }
}
