public import Coder
public import Form

extension Form {
    public enum Laws {}
}

extension Form.Laws {

    public static func reading<Coding: Form.Coding>(_ coding: Coding, givesBack value: Coding.Output) -> Bool where Coding.Output: Equatable {
        do throws(Form.Error) {
            var node = Form.Node.empty
            try coding.serialize(value, into: &node)
            return try coding.parse(&node) == value
        } catch {
            return false
        }
    }

    public static func shape<Coding: Form.Coding>(of coding: Coding, holds value: Coding.Output) -> Bool {
        var node = Form.Node.empty
        do throws(Form.Error) {
            try coding.serialize(value, into: &node)
        } catch {
            return false
        }
        let shape = coding.shape
        return shape.holds(node, among: shape.named)
    }

    public static func shape<Coding: Form.Coding>(of coding: Coding) -> Bool {
        var trail = Form.Shape.Trail()
        return coding.shape(in: &trail) == coding.shape
    }

    public static func text<Value: Form.Coded & Equatable>(of value: Value, in notation: Form.Notation = .bracketed) -> Bool {
        let record = Form.Record(Form.Member("value", Value.fields))
        do throws(Form.Error) {
            return try record.parse(record.text((value), in: notation), in: notation) == value
        } catch {
            return false
        }
    }
}
