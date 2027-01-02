#if Macros
    import Coder
    import Coder_Macros
    import Coder_Test_Support
    import Form
    import Form_Macros
    import JSON
    import JSON_Macros
    import Testing

    private enum Commas: Coder.Conversion {
        static func coded(_ value: [Int]) -> Swift.String { value.map(\.description).joined(separator: ",") }

        static func value(_ coded: Swift.String) throws(Coder.Refusal) -> [Int] {
            let values = coded.split(separator: ",").map { Int($0) }
            guard !values.contains(nil) else { throw Coder.Refusal(expected: "numbers between commas", text: coded) }
            return values.compactMap(\.self)
        }
    }

    @Form
    @Coded
    private struct Article: Coder::Coder.Article {
        @By(Coder.Description<UInt64>.self) @Also("id") @Also("number") var code: UInt64
        @By(Coder.Description<UInt64>.self) var codes: [UInt64]
        @By(Coder.Description<UInt64>.self) var previous: UInt64?
        @Absent var count: Int = 3
    }

    @Form
    private struct Initial: Equatable {
        static var usual: Int { 5 }

        var plain: Int = 1
        var optional: Int? = 2
        @Absent var taken: Int = Self.usual
        @Absent var none: Int? = nil
        @Absent(4) var given: Int = 9
        @By(whole: Commas.self) @Absent([7]) var list: [Int]
    }

    @Form
    private struct Open: Equatable {
        @Also("old") var name: String
        @Remaining var others: [String: String]
    }

    @Suite struct `Form Annotation Tests` {

        @Test func `a member without a mark stays required, whatever its initial value`() throws {
            #expect(throws: Form.Error.missing(path: ["plain"])) { try Initial.fields.parse("") }
            #expect(try Initial.fields.parse("plain=0").optional == nil)
        }

        @Test func `a member marked absent takes its initial value, or the value the mark gives`() throws {
            #expect(try Initial.fields.parse("plain=0") == Initial(plain: 0, optional: nil, taken: 5, none: nil, given: 4, list: [7]))
        }

        @Test func `a conversion of the whole member reads and writes one value`() throws {
            let value = Initial(plain: 0, optional: nil, list: [1, 2])
            #expect(try Initial.fields.pairs(value).last == Form.Pair("list", "1,2"))
            #expect(try Initial.fields.parse(Initial.fields.text(value)) == value)
            #expect(throws: Form.Error.invalid(path: ["list"], value: "\"1,x\"", expected: "numbers between commas")) {
                try Initial.fields.parse("plain=0&list=1,x")
            }
        }

        @Test func `the annotated record of the shared list reads back what it wrote, as a form and as JSON`() throws {
            let sample = Coder.annotated(Article.self)
            for value in sample.values {
                #expect(sample.isSame(try Article.fields.parse(Article.fields.text(value)), value))
                #expect(sample.isSame(try Article(json: value.json), value))
            }
        }

        @Test(arguments: ["code", "id", "number"])
        func `a member is read by each of its names and written by its first`(name: String) throws {
            let article = try Article.fields.parse("\(name)=9")
            #expect(article == Article(code: 9, codes: [], previous: nil, count: 3))
            #expect(try Article.fields.text(article) == "code=9&count=3")
            #expect(throws: Form.Error.invalid(path: [name], value: "\"x\"", expected: "UInt64 as text")) { try Article.fields.parse("\(name)=x") }
        }

        @Test func `two names of one member are a repeated name`() {
            #expect(throws: Form.Error.repeated(name: "id")) { try Article.fields.parse("code=1&id=1") }
            #expect(throws: Form.Error.repeated(name: "number")) { try Article.fields.parse("number=1&id=1") }
            #expect(throws: Form.Error.missing(path: ["code"])) { try Article.fields.parse("count=1") }
        }

        @Test func `a further name is no part of what remains`() throws {
            #expect(try Open.fields.parse("old=a&x=1") == Open(name: "a", others: ["x": "1"]))
        }
    }
#endif
