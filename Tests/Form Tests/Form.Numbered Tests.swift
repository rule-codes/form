import Coder
import Form
import Testing

@Suite
struct `Form.Numbered Tests` {

    struct Policy: Hashable, Form.Coded {
        var arn: String

        static var fields: Map<String, Self, Form.Error>.Coder<Form.Record<Form.Scalar<String>>> {
            Form.Record(Form.Member("arn", String.fields)).map(to: { Self(arn: $0) }, from: { $0.arn })
        }
    }

    typealias Attributes = Form.Numbered<Form.Entry<Form.Scalar<String>>>

    static var coder:
        Form.Record<
            Form.Scalar<String>, Form.Optional<Form.Numbered<Policy.Fields>>,
            Map<[(key: String, value: String)], [String: String], Form.Error>.Coder<Attributes>
        >
    {
        Form.Record(
            Form.Member("RoleArn", String.fields),
            Form.Member("PolicyArns", Form.Optional(Form.Numbered(Policy.fields, under: "member"))),
            Form.Member("Attributes", Form.Numbered.entries(Form.Entry(String.fields), under: "entry"))
        )
    }

    @Test
    func `The names of a dotted form count its elements from 1`() throws {
        let value = ("arn:1", [Policy(arn: "a"), Policy(arn: "b")] as [Policy]?, ["y": "2", "x": "1"])
        let text = try Self.coder.text(value, in: .dotted)
        #expect(
            text
                == "RoleArn=arn%3A1&PolicyArns.member.1.arn=a&PolicyArns.member.2.arn=b"
                + "&Attributes.entry.1.key=x&Attributes.entry.1.value=1&Attributes.entry.2.key=y&Attributes.entry.2.value=2"
        )
        let read = try Self.coder.parse(text, in: .dotted)
        #expect(read.0 == value.0)
        #expect(read.1 == value.1)
        #expect(read.2 == value.2)
    }

    @Test
    func `An empty list writes its name alone, and no list writes nothing`() throws {
        #expect(try Self.coder.text(("r", [], [:]), in: .dotted) == "RoleArn=r&PolicyArns=&Attributes=")
        #expect(try Self.coder.text(("r", nil, [:]), in: .dotted) == "RoleArn=r&Attributes=")
        #expect(try Self.coder.parse("RoleArn=r&PolicyArns=", in: .dotted).1 == [])
        #expect(try Self.coder.parse("RoleArn=r", in: .dotted).1 == nil)
    }

    @Test
    func `A number left out is refused`() {
        #expect(throws: Form.Error.self) { try Form.Numbered(String.fields).parse("1=a&3=b", in: .dotted) }
    }
}
