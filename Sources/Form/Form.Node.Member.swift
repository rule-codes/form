extension Form.Node {

    @frozen public struct Member: Sendable, Hashable {
        public let key: Swift.String
        public let node: Form.Node

        @inlinable
        public init(key: Swift.String, node: Form.Node) {
            self.key = key
            self.node = node
        }
    }
}
