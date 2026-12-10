public import Coder

extension Form.Coded where Self: RawRepresentable, RawValue: LosslessStringConvertible {

    @inlinable
    public static var fields: Map<RawValue, Self, Form.Error>.Coder<Form.Scalar<RawValue>> {
        Form.Scalar<RawValue>()
            .map(
                to: { raw throws(Form.Error) in
                    guard let value = Self(rawValue: raw) else {
                        throw .invalid(path: [], value: raw.description, expected: "\(Self.self)")
                    }
                    return value
                },
                from: { Self.raw(copy $0) }
            )
    }

    @inlinable
    internal static func raw(_ value: Self) -> RawValue {
        value.rawValue
    }
}
