import Form
import Testing

@Suite
struct `Form Integer Tests` {
    @Test
    func `the largest unsigned 64-bit number is read and written whole`() throws {
        var node = Form.Node.value("18446744073709551615")
        let value = try UInt64.fields.parse(&node)
        #expect(value == UInt64.max)
        var written = Form.Node.empty
        try UInt64.fields.serialize(value, into: &written)
        #expect(written == .value("18446744073709551615"))
    }

    @Test
    func `a value outside its type is refused`() {
        #expect(throws: Form.Error.self) {
            var node = Form.Node.value("18446744073709551616")
            _ = try UInt64.fields.parse(&node)
        }
        #expect(throws: Form.Error.self) {
            var node = Form.Node.value("-1")
            _ = try UInt32.fields.parse(&node)
        }
        #expect(throws: Form.Error.self) {
            var node = Form.Node.value("2147483648")
            _ = try Int32.fields.parse(&node)
        }
        #expect(throws: Form.Error.self) {
            var node = Form.Node.value("-1")
            _ = try UInt.fields.parse(&node)
        }
    }
}
