public import Coder

extension Form {

    @frozen public struct Numbered<Element: Form.Coding> {
        public let element: Element
        public let name: Swift.String?

        @inlinable
        public init(_ element: Element, under name: Swift.String? = nil) {
            self.element = element
            self.name = name
        }
    }
}

extension Form.Numbered: Sendable where Element: Sendable {}

extension Form.Numbered: Form.Coding {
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
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape { .array(element.shape(in: &trail), .numbered(under: name)) }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> [Element.Output] {
        if input == .value("") { return [] }
        let node = name.map { input[$0] } ?? input
        guard case .members(let members) = node else {
            guard node == .empty else { throw .shape(path: [], expected: "elements numbered from 1") }
            return []
        }
        var elements: [Element.Output] = []
        elements.reserveCapacity(members.count)
        for index in members.indices {
            let key = "\(index + 1)"
            do throws(Form.Error) {
                elements.append(try element.parse(node: node[key]))
            } catch {
                throw error.within(key)
            }
        }
        return elements
    }

    @inlinable
    public func serialize(_ output: borrowing [Element.Output], into buffer: inout Form.Node) throws(Form.Error) {
        let output = copy output
        var members: [Form.Node.Member] = []
        members.reserveCapacity(output.count)
        for (index, value) in output.enumerated() {
            var node = Form.Node.empty
            do throws(Form.Error) {
                try element.serialize(value, into: &node)
                if node == .empty { throw .shape(path: [], expected: "an element that writes a pair") }
            } catch {
                throw error.within("\(index + 1)")
            }
            members.append(Form.Node.Member(key: "\(index + 1)", node: node))
        }
        guard !members.isEmpty else {
            buffer = .value("")
            return
        }
        buffer = .members(members)
        if let name { buffer = .members([Form.Node.Member(key: name, node: buffer)]) }
    }
}

extension Form.Numbered: Swift.Equatable where Element: Swift.Equatable {}
extension Form.Numbered: Swift.Hashable where Element: Swift.Hashable {}
