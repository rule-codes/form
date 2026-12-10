extension Form {

    public protocol Coded {
        associatedtype Fields: Form.Coding<Self>

        static var fields: Fields { get }
    }
}
