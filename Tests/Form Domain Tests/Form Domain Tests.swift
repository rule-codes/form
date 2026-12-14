#if Domain
    import Coder
    import Domain
    import Form
    import Form_Domain
    import Testing

    extension Domain {
        @Suite
        struct Coding {
            @Suite
            struct Unit {}
        }
    }

    extension Domain.Coding.Unit {
        static var record: Form.Record<Map<String, Domain, Form.Error>.Coder<Form.Scalar<String>>> {
            Form.Record(Form.Member("domain", Domain.fields))
        }

        @Test
        func `a domain is written and read as its name`() throws {
            let domain = try Domain("mg.example.com")
            #expect(try Self.record.pairs(domain) == [Form.Pair("domain", "mg.example.com")])
            #expect(try Self.record.parse([Form.Pair("domain", "mg.example.com")]) == domain)
        }

        @Test
        func `a text that is no domain is refused`() {
            #expect(throws: Form.Error.invalid(path: ["domain"], value: "not a domain", expected: "domain name")) {
                try Self.record.parse([Form.Pair("domain", "not a domain")])
            }
        }
    }
#endif
