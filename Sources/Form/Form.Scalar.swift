import Coder

extension Form {

    @frozen public struct Scalar<Value: LosslessStringConvertible> {

        @inlinable
        public init() {}
    }
}

extension Form.Scalar: Form.Coding {
    public typealias Input = Form.Node
    public typealias Output = Value
    public typealias Buffer = Form.Node
    public typealias Failure = Form.Error

    @inlinable
    public var shape: Form.Shape { .scalar(.init(of: Value.self)) }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> Value {
        switch input {
        case .empty: throw .missing(path: [])
        case .members: throw .shape(path: [], expected: "a value")
        case .values: throw .repeated(name: "")

        case .value(let text):
            guard let value = Value(text) else {
                throw .invalid(path: [], value: text, expected: "\(Value.self)")
            }
            return value
        }
    }

    @inlinable
    public func serialize(_ output: borrowing Value, into buffer: inout Form.Node) throws(Form.Error) {
        buffer = .value((copy output).description)
    }
}

extension Form.Scalar: Swift.Equatable where Value: Swift.Equatable {}
extension Form.Scalar: Swift.Hashable where Value: Swift.Hashable {}
