public import Coder

extension Form {

    @frozen public struct Array<Element: Form.Coding> {
        public let element: Element

        @inlinable
        public init(_ element: Element) {
            self.element = element
        }
    }
}

extension Form.Array: Sendable where Element: Sendable {}

extension Form.Array: Form.Coding {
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
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape { .array(element.shape(in: &trail), .indexed) }

    @inlinable
    public func parse(_ input: inout Form.Node) throws(Form.Error) -> [Element.Output] {
        switch input {
        case .empty: return []
        case .value, .values: throw .shape(path: [], expected: "elements")

        case .members(let members):
            let ordered = try Self.ordered(members)
            var elements: [Element.Output] = []
            elements.reserveCapacity(ordered.count)
            for member in ordered {
                do throws(Form.Error) {
                    elements.append(try element.parse(node: member.node))
                } catch {
                    throw error.within(member.key)
                }
            }
            return elements
        }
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
                throw error.within("\(index)")
            }
            members.append(Form.Node.Member(key: "\(index)", node: node))
        }
        buffer = members.isEmpty ? .empty : .members(members)
    }
}

extension Form.Array {

    @usableFromInline
    static func ordered(_ members: [Form.Node.Member]) throws(Form.Error) -> [Form.Node.Member] {
        guard !members.allSatisfy({ $0.key.isEmpty }) else { return members }
        var slots = [Form.Node.Member?](repeating: nil, count: members.count)
        for member in members {
            guard let index = Swift.Int(member.key), index >= 0, index < slots.count, slots[index] == nil else {
                throw .shape(path: [member.key], expected: "an index below \(members.count)")
            }
            slots[index] = member
        }
        return slots.compactMap { $0 }
    }
}

extension Form.Array: Swift.Equatable where Element: Swift.Equatable {}
extension Form.Array: Swift.Hashable where Element: Swift.Hashable {}
