#if Macros
    import Coder_Macros
    import Form
    import Form_Macros
    import Testing

    enum `Stripe Checkout Session Tests` {}

    extension `Stripe Checkout Session Tests` {
        @Form(keys: .snake)
        struct Create: Equatable, Sendable {
            enum Mode: String, Form.Coded, Sendable {
                case payment
                case subscription
            }

            var mode: Mode
            @Named("success_url") var successURL: String
            @Named("cancel_url") var cancelURL: String
            var lineItems: [Item]
            var metadata: [String: String]
            var customerEmail: String?
            var expand: [String]
        }
    }

    extension `Stripe Checkout Session Tests`.Create {
        @Form(keys: .snake)
        struct Item: Equatable, Sendable {
            var priceData: Price
            var quantity: Int
        }

        @Form(keys: .snake)
        struct Price: Equatable, Sendable {
            var currency: String
            var unitAmount: Int64
            var productData: Product
            var recurring: Recurring?
        }

        @Form
        struct Product: Equatable, Sendable {
            var name: String
        }

        @Form
        struct Recurring: Equatable, Sendable {
            enum Interval: String, Form.Coded, Sendable {
                case month
                case year
            }

            var interval: Interval
        }
    }

    extension `Stripe Checkout Session Tests` {
        static let create = Create(
            mode: .subscription,
            successURL: "https://example.com/success?session={CHECKOUT_SESSION_ID}",
            cancelURL: "https://example.com/cancel",
            lineItems: [
                Create.Item(
                    priceData: Create.Price(
                        currency: "eur",
                        unitAmount: 2000,
                        productData: Create.Product(name: "Pro plan"),
                        recurring: Create.Recurring(interval: .month)
                    ),
                    quantity: 1
                ),
                Create.Item(
                    priceData: Create.Price(
                        currency: "eur",
                        unitAmount: 500,
                        productData: Create.Product(name: "Setup"),
                        recurring: nil
                    ),
                    quantity: 2
                ),
            ],
            metadata: ["plan": "pro", "order": "6735"],
            customerEmail: nil,
            expand: ["line_items"]
        )

        static let pairs: [Form.Pair] = [
            Form.Pair("mode", "subscription"),
            Form.Pair("success_url", "https://example.com/success?session={CHECKOUT_SESSION_ID}"),
            Form.Pair("cancel_url", "https://example.com/cancel"),
            Form.Pair("line_items[0][price_data][currency]", "eur"),
            Form.Pair("line_items[0][price_data][unit_amount]", "2000"),
            Form.Pair("line_items[0][price_data][product_data][name]", "Pro plan"),
            Form.Pair("line_items[0][price_data][recurring][interval]", "month"),
            Form.Pair("line_items[0][quantity]", "1"),
            Form.Pair("line_items[1][price_data][currency]", "eur"),
            Form.Pair("line_items[1][price_data][unit_amount]", "500"),
            Form.Pair("line_items[1][price_data][product_data][name]", "Setup"),
            Form.Pair("line_items[1][quantity]", "2"),
            Form.Pair("metadata[order]", "6735"),
            Form.Pair("metadata[plan]", "pro"),
            Form.Pair("expand[0]", "line_items"),
        ]

        @Suite
        struct `Create request` {
            @Test
            func `writes the pairs Stripe documents`() throws {
                #expect(try Create.fields.pairs(create) == pairs)
            }

            @Test
            func `reads its pairs back`() throws {
                #expect(try Create.fields.parse(pairs) == create)
            }

            @Test
            func `reads its percent-encoded text back`() throws {
                let text = try Create.fields.text(create)
                #expect(text.hasPrefix("mode=subscription&success_url=https%3A%2F%2Fexample.com%2Fsuccess%3Fsession%3D%7BCHECKOUT_SESSION_ID%7D&"))
                #expect(text.contains("&line_items%5B0%5D%5Bprice_data%5D%5Bcurrency%5D=eur&"))
                #expect(try Create.fields.parse(text) == create)
            }

            @Test
            func `reads pairs in any order, indices out of order and names it does not know`() throws {
                let shuffled = pairs.reversed() + [Form.Pair("unknown[deep]", "x")]
                #expect(try Create.fields.parse(Array(shuffled)) == create)
            }

            @Test
            func `reads expand with empty brackets in their order`() throws {
                let read = try Create.fields.parse(pairs.dropLast() + [Form.Pair("expand[]", "line_items"), Form.Pair("expand[]", "customer")])
                #expect(read.expand == ["line_items", "customer"])
            }

            @Test
            func `names the full path of a missing value`() {
                #expect(throws: Form.Error.missing(path: ["line_items", "1", "quantity"])) {
                    try Create.fields.parse(pairs.filter { $0.name != "line_items[1][quantity]" })
                }
            }
        }
    }
#endif
