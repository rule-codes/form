extension Form.Shape {

    // UNFROZEN: the kinds of text a value is written as, which may gain a date or a choice
    public enum Kind: Swift.Hashable, Swift.Sendable {
        case text
        case boolean
        case integer
        case number
    }
}

extension Form.Shape.Kind {

    @inlinable
    public init<Value>(of _: Value.Type) {
        switch ObjectIdentifier(Value.self) {
        case ObjectIdentifier(Swift.Bool.self): self = .boolean

        case ObjectIdentifier(Swift.Int.self), ObjectIdentifier(Swift.Int32.self), ObjectIdentifier(Swift.Int64.self),
            ObjectIdentifier(Swift.UInt.self), ObjectIdentifier(Swift.UInt32.self), ObjectIdentifier(Swift.UInt64.self):
            self = .integer

        case ObjectIdentifier(Swift.Double.self): self = .number
        default: self = .text
        }
    }
}
