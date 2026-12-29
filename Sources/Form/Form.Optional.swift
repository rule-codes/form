public import Coder

extension Form {

    @frozen public struct Optional<Wrapped: Form.Coding> {
        public let wrapped: Wrapped
        public let nulls: Coder.Nulls

        @inlinable
        public init(_ wrapped: Wrapped, nulls: Coder.Nulls = .omitted) {
            self.wrapped = wrapped
            self.nulls = nulls
        }
    }
}

extension Form.Optional: Sendable where Wrapped: Sendable {}

extension Form.Optional: Form.Coding {
    public typealias Input = Form.Node
    public typealias Output = Wrapped.Output?
    public typealias Buffer = Form.Node
    public typealias Failure = Form.Error

    @inlinable
    public var shape: Form.Shape {
        var trail = Form.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape { .optional(wrapped.shape(in: &trail)) }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> Wrapped.Output? {
        switch input {
        case .empty: return nil
        case .value("") where nulls == .written: return nil

        case .value(""):
            do throws(Form.Error) {
                return try wrapped.parse(&input)
            } catch {
                return nil
            }

        default: return try wrapped.parse(&input)
        }
    }

    @inlinable
    public func serialize(_ output: borrowing Wrapped.Output?, into buffer: inout Form.Node) throws(Form.Error) {
        guard let value = copy output else {
            if nulls == .written { buffer = .value("") }
            return
        }
        try wrapped.serialize(value, into: &buffer)
        switch buffer {
        case .empty: throw .shape(path: [], expected: "a present value that writes a pair")

        case .value("") where nulls == .written:
            throw .invalid(path: [], value: "", expected: "a value that is not empty, which reads as none")

        default: break
        }
    }
}

extension Form.Optional: Swift.Equatable where Wrapped: Swift.Equatable {}
extension Form.Optional: Swift.Hashable where Wrapped: Swift.Hashable {}
