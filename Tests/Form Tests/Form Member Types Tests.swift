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

        @Suite
        struct Test {
            @Test
            func `a member type named Failure is coded and parsed back`() throws {
                let order = Order(failure: .declined, earlier: [.expired, .declined], later: .expired)
                let text = try Order.fields.text(order)
                #expect(try Order.fields.parse(text) == order)
            }
        }
    }
#endif
