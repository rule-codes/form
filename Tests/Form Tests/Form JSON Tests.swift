#if Macros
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

        @Coded(keys: .snake, nulls: .omitted)
        @Form(keys: .snake)
        struct Item: Equatable, Sendable {
            var quantity: Cardinal
        }

        enum Reference: String, Equatable, Sendable, Form.Coded, JSON.Coded {
            case first = "cs_1"
        }

        @Coded(keys: .snake, nulls: .omitted)
        @Form(keys: .snake)
        struct Page<ID: Form.Coded & JSON.Coded & Equatable & Sendable>: Equatable, Sendable {
            var limit: Int?
            var startingAfter: ID?
        }

        @Suite
        struct `One record with both macros` {
            @Test
            func `codes a generic record with its parameters`() throws {
                let page = Page<Reference>(limit: 2, startingAfter: .first)
                #expect(try Page<Reference>.fields.pairs(page) == [Form.Pair("limit", "2"), Form.Pair("starting_after", "cs_1")])
                #expect(try Page<Reference>.fields.parse("limit=2&starting_after=cs_1") == page)
                #expect(try Page<Reference>.coder.parse(#"{"limit":2,"starting_after":"cs_1"}"#) == page)
            }

            @Test
            func `codes a record nested in a generic record`() throws {
                let cursor = Page<Reference>.Cursor(endingBefore: .first)
                #expect(try Page<Reference>.Cursor.fields.pairs(cursor) == [Form.Pair("ending_before", "cs_1")])
                #expect(try Page<Reference>.Cursor.fields.parse("ending_before=cs_1") == cursor)
                #expect(try Page<Reference>.Cursor.coder.parse(#"{"ending_before":"cs_1"}"#) == cursor)
            }

            @Test
            func `codes a count as a whole number from 0`() throws {
                let item = Item(quantity: 2)
                #expect(try Item.fields.pairs(item) == [Form.Pair("quantity", "2")])
                #expect(try Item.fields.parse("quantity=2") == item)
                #expect(try Item.coder.parse(#"{"quantity":2}"#) == item)
                #expect(throws: Form.Error.self) { try Item.fields.parse("quantity=-1") }
            }

            @Test
            func `codes the same keys as a form and as JSON`() throws {
                let request = Request(link: "https://example.com", unitAmount: 5, note: nil)
                #expect(try Request.fields.pairs(request) == [Form.Pair("url", "https://example.com"), Form.Pair("unit_amount", "5")])
                #expect(try Request.coder.parse(#"{"url":"https://example.com","unit_amount":5}"#) == request)
            }
        }
    }

    extension `Form JSON Tests`.Page {
        @Coded(keys: .snake, nulls: .omitted)
        @Form(keys: .snake)
        struct Cursor: Equatable, Sendable {
            var endingBefore: ID?
        }
    }
#endif
