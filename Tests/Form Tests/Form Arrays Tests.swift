#if Macros
    import Coder_Macros
    import Form
    import Form_Macros
    import Testing

    enum `Form Arrays Tests` {}

    extension `Form Arrays Tests` {
        @Form(arrays: .repeated)
        struct Invite: Equatable, Sendable {
            var teammate: [String]
            var quantity: Int
        }

        @Form(absent: .omitted)
        struct Seat: Equatable, Sendable {
            @Absent(false) var taking: Bool
            @Absent(1) var quantity: Int
        }

        @Form
        struct Indexed: Equatable, Sendable {
            var teammate: [String]
        }

        @Suite
        struct Test {
            @Test
            func `with repeated arrays an array member is its name given once for each element`() throws {
                let invite = Invite(teammate: ["a@example.com", "b@example.com"], quantity: 2)
                #expect(try Invite.fields.text(invite) == "teammate=a%40example.com&teammate=b%40example.com&quantity=2")
                #expect(try Invite.fields.parse("quantity=2&teammate=a%40example.com&teammate=b%40example.com") == invite)
            }

            @Test
            func `with omitted absent values a member equal to its absent value writes no pair`() throws {
                #expect(try Seat.fields.pairs(Seat(taking: false, quantity: 1)) == [])
                #expect(try Seat.fields.pairs(Seat(taking: true, quantity: 3)) == [Form.Pair("taking", "true"), Form.Pair("quantity", "3")])
                #expect(try Seat.fields.parse("") == Seat(taking: false, quantity: 1))
            }

            @Test
            func `by default an array member is indexed`() throws {
                #expect(try Indexed.fields.pairs(Indexed(teammate: ["a", "b"])) == [Form.Pair("teammate[0]", "a"), Form.Pair("teammate[1]", "b")])
            }
        }
    }
#endif
