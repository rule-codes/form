#if Macros
    import Coder_Macros
    public import Form
    import Form_Macros
    import Testing

    @Form
    struct Input: Equatable, Sendable {
        var a: Int
    }

    @Form
    struct Body: Equatable, Sendable {
        var a: Int
    }

    enum `Form Declarations Tests` {}

    public enum Shown {}

    extension Shown {
        @Form
        public struct Open: Equatable, Sendable {
            var a: Int
        }
    }

    extension `Form Declarations Tests` {
        @Form
        struct Stored: Equatable, Sendable {
            var a, b: Int
            var x: Int = 0 { didSet {} }
            let version: Int = 1
            lazy var z: Int = 3
        }

        @Form
        struct Named: Equatable, Sendable {
            enum Kind: String, Form.Coded, Sendable {
                case one
            }

            static var d: Kind { .one }

            var k: Self.Kind
            @Absent(Self.d) var other: Kind
        }

        @Form
        struct Generic<Output: Form.Coded & Equatable & Sendable>: Equatable, Sendable where Output.Fields: Sendable {
            var value: Output
        }

        @Form
        struct Conditional: Equatable, Sendable {
            #if Macros
                enum Failure: String, Form.Coded, Sendable {
                    case no
                }
            #endif

            var failure: Failure
        }

        @Form
        struct Unwrapped: Equatable, Sendable {
            var d: Int!
        }

        @Form
        public struct Internal: Equatable {
            enum Kind: String, Form.Coded {
                case one
            }

            var kind: Kind
        }

        @Form
        struct Hidden: Equatable {
            private enum Kind: String, Form.Coded {
                case one
            }

            private var kind: Kind = .one

        }

        @Form
        struct Keyword: Equatable, Sendable {
            var `inout`: Int
            var `default`: Int
        }

        @Form
        struct Word: Equatable, Sendable {
            var `self`: Int
            var `init`: Int?
        }

        enum Vendor {
            struct Form {}

            @Form_Macros::Form
            struct Filter: Equatable, Sendable {
                var label: String
                var ids: [Int]?
            }
        }

        @Form
        struct Pack<each T>: Equatable, Sendable {
            var a: Int
        }

        @Suite
        struct Unit {
            @Test
            func `stored variables are coded, constants and lazy variables are not`() throws {
                var value = Stored(a: 1, b: 2)
                value.x = 9

                #expect(try Stored.fields.text(value) == "a=1&b=2&x=9")
                #expect(try Stored.fields.parse("a=1&b=2&x=9").x == 9)
            }

            @Test
            func `member types resolve in the scope of the struct`() throws {
                #expect(try Named.fields.parse("k=one").other == .one)
                #expect(try Generic<Int>.fields.text(Generic(value: 1)) == "value=1")
                #expect(try Conditional.fields.text(Conditional(failure: .no)) == "failure=no")
                #expect(try Input.fields.text(Input(a: 1)) == "a=1")
                #expect(try Body.fields.text(Body(a: 1)) == "a=1")
                #expect(try Shown.Open.fields.text(Shown.Open(a: 1)) == "a=1")
                #expect(try Internal.fields.text(Internal(kind: .one)) == "kind=one")
            }

            @Test
            func `an implicitly unwrapped optional is coded as an optional`() throws {
                #expect(try Unwrapped.fields.parse("d=3").d == 3)
                #expect(try Unwrapped.fields.parse("").d == nil)
            }

            @Test
            func `a record beside a type named Form is coded by this module`() throws {
                #expect(try Vendor.Filter.fields.parse("label=a") == Vendor.Filter(label: "a", ids: nil))
            }

            @Test
            func `a member named self or init is written as the member`() throws {
                let word = Word(self: 1, init: 2)
                #expect(try Word.fields.text(word) == "self=1&init=2")
                #expect(try Word.fields.parse("self=1&init=2") == word)
            }

            @Test
            func `a keyword names a member, and a pack is a generic parameter`() throws {
                #expect(try Keyword.fields.text(Keyword(`inout`: 1, default: 2)) == "inout=1&default=2")
                #expect(try Pack<Int, String>.fields.text(Pack(a: 1)) == "a=1")
            }
        }
    }
#endif
