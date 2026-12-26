#if JSON
    public import Form
    public import JSON

    extension JSON::JSON.Shape {

        public init(_ shape: Form.Shape) {
            self =
                switch shape {
                case .any: .any
                case .scalar(.text): .string
                case .scalar(.boolean): .boolean
                case .scalar(.integer): .integer
                case .scalar(.number): .number
                case .dictionary(let value): .dictionary(Self(value))
                case .array(let element, _): .array(Self(element))
                case .optional(let wrapped), .removable(let wrapped): .optional(Self(wrapped))

                case .record(let members):
                    .object(
                        members.compactMap { member in
                            member.place.key.map { Member(key: $0, shape: Self(member.shape), isRequired: member.isRequired) }
                        }
                    )
                }
        }
    }
#endif
