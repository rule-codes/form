import Coder
import Form
import Testing

@Suite struct `Coder.Text+Form.Coded Tests` {

    @Test(arguments: [("7", 7), ("007", 7), ("seven", nil)] as [(String, Int64?)])
    func `a text is written as it was read, with its value where it has one`(text: String, value: Int64?) throws {
        var node = Form.Node.value(text)
        let read = try Coder.Text<Int64>.fields.parse(&node)
        #expect(read.value == value)
        var written = Form.Node.empty
        try Coder.Text<Int64>.fields.serialize(read, into: &written)
        #expect(written == .value(text))
    }

    @Test
    func `a value gives its text`() throws {
        #expect(try Coder.Text<Int64>(7).text == "7")
    }
}
