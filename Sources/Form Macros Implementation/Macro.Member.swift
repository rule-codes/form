#if Macros
    import Coder_Macro_Support
    import SwiftSyntax

    extension Macro {
        struct Member {
            let name: String
            let key: String
            let type: TypeSyntax
            let absent: String?
            let nulls: Nulls
            let arrays: Arrays
            let omitted: Bool
        }
    }

    extension Macro.Member {
        static func all(of record: StructDeclSyntax, keys: Keys, nulls: Nulls, arrays: Arrays, omitted: Bool) -> [Self] {
            record.stored.map { name, type, attributes in
                let key = attributes.argument(of: "Named") ?? "\"\(keys == .snake ? name.snake : name)\""
                return Self(name: name, key: key, type: type, absent: attributes.argument(of: "Absent"), nulls: nulls, arrays: arrays, omitted: omitted)
            }
        }

        func coder(for type: TypeSyntax, aliases: inout [String]) -> String {
            if let wrapped = type.wrapped {
                let inner = coder(for: wrapped, aliases: &aliases)
                return nulls == .written ? "Form.Optional(\(inner), nulls: .written)" : "Form.Optional(\(inner))"
            }
            if let element = type.element {
                let inner = coder(for: element, aliases: &aliases)
                return arrays == .repeated ? "Form.Repeated(\(inner))" : "Form.Array(\(inner))"
            }
            if let pair = type.pair, ["String", "Swift.String"].contains(pair.key.trimmedDescription) {
                return "Form.Dictionary(\(coder(for: pair.value, aliases: &aliases)))"
            }
            let alias = "__Form\(aliases.count)"
            aliases.append(type.trimmedDescription)
            return "\(alias).fields"
        }

        func expression(absent index: Int, aliases: inout [String]) -> String {
            let value = absent.map { _ in ", absent: __FormSelf.__FormAbsent\(index)\(omitted ? ", omitted: .omitted" : "")" } ?? ""
            return "Form.Member(\(key), \(coder(for: type, aliases: &aliases))\(value))"
        }
    }
#endif
