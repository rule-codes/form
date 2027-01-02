import Form

extension Form.Shape.Kind {

    func holds(_ text: String) -> Bool {
        switch self {
        case .text: true
        case .boolean: Bool(text) != nil
        case .number: Double(text) != nil
        case .integer: text.utf8.first == UInt8(ascii: "-") ? Int64(text) != nil : UInt64(text) != nil
        }
    }
}
