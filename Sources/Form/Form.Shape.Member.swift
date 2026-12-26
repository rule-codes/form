extension Form.Shape {

    // UNFROZEN: a member of a record may gain fields, such as a description
    public struct Member: Swift.Hashable, Swift.Sendable {
        public var place: Form.Node.Place
        public var shape: Form.Shape
        public var isRequired: Swift.Bool

        @inlinable
        public init(_ place: Form.Node.Place, _ shape: Form.Shape, isRequired: Swift.Bool) {
            self.place = place
            self.shape = shape
            self.isRequired = isRequired
        }
    }
}
