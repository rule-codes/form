public import Coder

extension Form {

    @frozen public struct Repeated<Element: Form.Coding> {
        public let element: Element

        @inlinable
        public init(_ element: Element) {
            self.element = element
        }
    }
}

extension Form.Repeated: Sendable where Element: Sendable {}

extension Form.Repeated: Form.Coding {
    public typealias Input = Form.Node
    public typealias Output = [Element.Output]
    public typealias Buffer = Form.Node
    public typealias Failure = Form.Error

    @inlinable
    public var shape: Form.Shape {
        var trail = Form.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape { .array(element.shape(in: &trail), .repeated) }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> [Element.Output] {
        let texts: [Swift.String]
        switch input {
        case .empty: return []
        case .value(let text): texts = [text]
        case .values(let values): texts = values
        case .members: throw .shape(path: [], expected: "a value for each time the name is given")
        }
        var elements: [Element.Output] = []
        elements.reserveCapacity(texts.count)
        for text in texts {
            elements.append(try element.parse(node: .value(text)))
        }
        return elements
    }

    @inlinable
    public func serialize(_ output: borrowing [Element.Output], into buffer: inout Form.Node) throws(Form.Error) {
        let output = copy output
        var texts: [Swift.String] = []
        texts.reserveCapacity(output.count)
        for value in output {
            var node = Form.Node.empty
            try element.serialize(value, into: &node)
            guard case .value(let text) = node else { throw .shape(path: [], expected: "a value for each element") }
            texts.append(text)
        }
        switch texts.count {
        case 0: buffer = .empty
        case 1: buffer = .value(texts[0])
        default: buffer = .values(texts)
        }
    }
}

extension Form.Repeated: Swift.Equatable where Element: Swift.Equatable {}
extension Form.Repeated: Swift.Hashable where Element: Swift.Hashable {}
