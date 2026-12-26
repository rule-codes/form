#if JSON
    public import Form
    public import JSON

    extension JSON::JSON.Shape {

        public init(_ shape: Form.Shape) {
            self.init(shape) { $0 }
        }

        init(_ shape: Form.Shape, naming: (String) -> String) {
            self =
                switch shape {
                case .any: .any
                case .scalar(.text): .string
                case .scalar(.boolean): .boolean
                case .scalar(.integer): .integer
                case .scalar(.number): .number
                case .dictionary(let value): .dictionary(Self(value, naming: naming))
                case .array(let element, _): .array(Self(element, naming: naming))
                case .optional(let wrapped), .removable(let wrapped): .optional(Self(wrapped, naming: naming))
                case .named(let name, let shape): .named(naming(name), Self(shape, naming: naming))
                case .reference(let name): .reference(naming(name))

                case .record(let members):
                    .object(
                        members.compactMap { member in
                            member.place.key.map { Member(key: $0, shape: Self(member.shape, naming: naming), isRequired: member.isRequired) }
                        }
                    )
                }
        }
    }
#endif
