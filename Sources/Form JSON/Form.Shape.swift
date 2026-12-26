#if JSON
    import Form

    extension Form.Shape {

        var isRemovable: Bool {
            switch self {
            case .removable: true
            case .optional(let wrapped), .named(_, let wrapped): wrapped.isRemovable
            default: false
            }
        }
    }

    extension Form.Shape {

        var definitions: [String: Form.Shape] {
            var found: [String: Form.Shape] = [:]
            define(into: &found)
            return found
        }

        private func define(into found: inout [String: Form.Shape]) {
            switch self {
            case .any, .scalar, .reference: break
            case .dictionary(let shape), .array(let shape, _), .optional(let shape), .removable(let shape): shape.define(into: &found)

            case .named(let name, let shape):
                found[name] = shape
                shape.define(into: &found)

            case .record(let members):
                for member in members { member.shape.define(into: &found) }
            }
        }
    }
#endif
