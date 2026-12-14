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

        static func coder(for type: TypeSyntax, nulls: Nulls, arrays: Arrays) -> String {
            if let optional = type.as(OptionalTypeSyntax.self) {
                let wrapped = coder(for: optional.wrappedType.trimmed, nulls: nulls, arrays: arrays)
                return nulls == .written ? "Form.Optional(\(wrapped), nulls: .written)" : "Form.Optional(\(wrapped))"
            }
            if let array = type.as(ArrayTypeSyntax.self) {
                let element = coder(for: array.element.trimmed, nulls: nulls, arrays: arrays)
                return arrays == .repeated ? "Form.Repeated(\(element))" : "Form.Array(\(element))"
            }
            if let dictionary = type.as(DictionaryTypeSyntax.self),
                ["String", "Swift.String"].contains(dictionary.key.trimmedDescription)
            {
                return "Form.Dictionary(\(coder(for: dictionary.value.trimmed, nulls: nulls, arrays: arrays)))"
            }
            return "\(type.trimmedDescription).fields"
        }

        var expression: String {
            "Form.Member(\(key), \(Self.coder(for: type, nulls: nulls, arrays: arrays))\(absent.map { ", absent: \($0)\(omitted ? ", omitted: .omitted" : "")" } ?? ""))"
        }
    }
#endif
