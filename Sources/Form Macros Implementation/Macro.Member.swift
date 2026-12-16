#if Macros
    import Coder_Macro_Support
    import SwiftSyntax

    extension Macro {
        struct Member {
            let name: String
            let key: String
            let type: TypeSyntax
            let qualified: String
            let members: Set<String>
            let absent: String?
            let nulls: Nulls
            let arrays: Arrays
            let omitted: Bool
        }
    }

    extension Macro.Member {
        static func all(of record: StructDeclSyntax, qualified: String, keys: Keys, nulls: Nulls, arrays: Arrays, omitted: Bool) -> [Self] {
            let members = record.memberTypes
            return record.stored.map { name, type, attributes in
                let key = attributes.argument(of: "Named") ?? "\"\(keys == .snake ? name.snake : name)\""
                return Self(name: name, key: key, type: type, qualified: qualified, members: members, absent: attributes.argument(of: "Absent"), nulls: nulls, arrays: arrays, omitted: omitted)
            }
        }

        static func coder(for type: TypeSyntax, qualified: String, members: Set<String>, nulls: Nulls, arrays: Arrays) -> String {
            if let optional = type.as(OptionalTypeSyntax.self) {
                let wrapped = coder(for: optional.wrappedType.trimmed, qualified: qualified, members: members, nulls: nulls, arrays: arrays)
                return nulls == .written ? "Form.Optional(\(wrapped), nulls: .written)" : "Form.Optional(\(wrapped))"
            }
            if let array = type.as(ArrayTypeSyntax.self) {
                let element = coder(for: array.element.trimmed, qualified: qualified, members: members, nulls: nulls, arrays: arrays)
                return arrays == .repeated ? "Form.Repeated(\(element))" : "Form.Array(\(element))"
            }
            if let dictionary = type.as(DictionaryTypeSyntax.self),
                ["String", "Swift.String"].contains(dictionary.key.trimmedDescription)
            {
                return "Form.Dictionary(\(coder(for: dictionary.value.trimmed, qualified: qualified, members: members, nulls: nulls, arrays: arrays)))"
            }
            let written = type.trimmedDescription
            let first = written.prefix { $0 != "." && $0 != "<" }
            return "\(members.contains(String(first)) ? qualified + "." : "")\(written).fields"
        }

        var expression: String {
            "Form.Member(\(key), \(Self.coder(for: type, qualified: qualified, members: members, nulls: nulls, arrays: arrays))\(absent.map { ", absent: \($0)\(omitted ? ", omitted: .omitted" : "")" } ?? ""))"
        }
    }
#endif

#if Macros
    extension StructDeclSyntax {
        var memberTypes: Set<String> {
            var names: Set<String> = []
            for member in memberBlock.members {
                switch member.decl.as(DeclSyntax.self) {
                case let declaration? where declaration.is(StructDeclSyntax.self):
                    names.insert(declaration.cast(StructDeclSyntax.self).name.text)

                case let declaration? where declaration.is(EnumDeclSyntax.self):
                    names.insert(declaration.cast(EnumDeclSyntax.self).name.text)

                case let declaration? where declaration.is(ClassDeclSyntax.self):
                    names.insert(declaration.cast(ClassDeclSyntax.self).name.text)

                case let declaration? where declaration.is(ActorDeclSyntax.self):
                    names.insert(declaration.cast(ActorDeclSyntax.self).name.text)

                case let declaration? where declaration.is(TypeAliasDeclSyntax.self):
                    names.insert(declaration.cast(TypeAliasDeclSyntax.self).name.text)

                default: break
                }
            }
            return names
        }
    }
#endif
