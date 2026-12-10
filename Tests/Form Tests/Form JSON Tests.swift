import Coder_Macros
import Form
import Form_Macros
import JSON
import JSON_Macros
import Testing

enum `Form JSON Tests` {}

extension `Form JSON Tests` {
    @Coded(keys: .snake, nulls: .omitted)
    @Form(keys: .snake)
    struct Request: Equatable, Sendable {
        @Named("url") var link: String
        var unitAmount: Int
        var note: String?
    }

    @Suite
    struct `One record with both macros` {
        @Test
        func `codes the same keys as a form and as JSON`() throws {
            let request = Request(link: "https://example.com", unitAmount: 5, note: nil)
            #expect(try Request.fields.pairs(request) == [Form.Pair("url", "https://example.com"), Form.Pair("unit_amount", "5")])
            #expect(try Request.coder.parse(#"{"url":"https://example.com","unit_amount":5}"#) == request)
        }
    }
}
