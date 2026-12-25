#if Macros
    import Coder_Macros
    import Form
    import Form_Macros
    import Testing

    enum `Form Member Types Tests` {}

    extension `Form Member Types Tests` {
        @Form
        struct Order: Equatable, Sendable {
            enum Failure: String, Form.Coded, Equatable, Sendable {
                case declined
                case expired
            }

            var failure: Failure
            var earlier: [Failure]
            var later: Failure?
        }

        @Form
        struct Message: Equatable, Sendable {
            var subject: String
            @Prefixed("h:")
            var headers: [String: String]
        }

        @Suite
        struct Test {
            @Test
            func `a prefixed dictionary writes one field for each entry under the prefix and reads back`() throws {
                let message = Message(subject: "Hi", headers: ["Reply-To": "a", "X-Note": "b"])
                let pairs = try Message.fields.pairs(message)
                #expect(pairs.map(\.name).sorted() == ["h:Reply-To", "h:X-Note", "subject"])
                #expect(try Message.fields.parse(pairs) == message)
                #expect(try Message.fields.pairs(Message(subject: "Hi", headers: [:])).map(\.name) == ["subject"])
            }

            @Test
            func `a member type named Failure is coded and parsed back`() throws {
                let order = Order(failure: .declined, earlier: [.expired, .declined], later: .expired)
                let text = try Order.fields.text(order)
                #expect(try Order.fields.parse(text) == order)
            }
        }
    }
#endif
#if Macros
    extension `Form Member Types Tests` {
        @Form
        struct Extra: Equatable, Sendable {
            var subject: String
            @Prefixed("h:")
            var headers: [String: String]
            @Remaining
            var additional: [String: String]
        }

        @Suite
        struct Unclaimed {
            @Test
            func `the fields no other member takes are kept, and written back as they came`() throws {
                let extra = Extra(subject: "Hi", headers: ["X": "a"], additional: ["tag": "b", "other": "c"])
                let pairs = try Extra.fields.pairs(extra)
                #expect(pairs.map(\.name).sorted() == ["h:X", "other", "subject", "tag"])
                #expect(try Extra.fields.parse(pairs) == extra)
                #expect(try Extra.fields.parse("subject=Hi") == Extra(subject: "Hi", headers: [:], additional: [:]))
            }
        }
    }
#endif
