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
            let isPrefixed: Bool
            let isRemaining: Bool
        }
    }

    extension Macro.Member {
        static func all(of record: StructDeclSyntax, keys: Keys, nulls: Nulls, arrays: Arrays, omitted: Bool) -> [Self] {
            record.stored.map { name, type, attributes in
                let prefix = attributes.argument(of: "Prefixed")
                let isRemaining = attributes.marks("Remaining")
                let key = isRemaining ? "\"\"" : prefix ?? attributes.argument(of: "Named") ?? "\"\(keys == .snake ? name.snake : name)\""
                return Self(
                    name: name,
                    key: key,
                    type: type,
                    absent: attributes.argument(of: "Absent") ?? (prefix == nil && !isRemaining ? nil : "[:]"),
                    nulls: nulls,
                    arrays: arrays,
                    omitted: omitted,
                    isPrefixed: prefix != nil,
                    isRemaining: isRemaining
                )
            }
        }

        func coder(for type: TypeSyntax, aliases: inout [String]) -> (type: String, value: String) {
            if let wrapped = type.wrapped {
                let inner = coder(for: wrapped, aliases: &aliases)
                let nulls = nulls == .written ? ", nulls: .written" : ""
                return ("Form::Form.Optional<\(inner.type)>", "Form::Form.Optional(\(inner.value)\(nulls))")
            }
            if let element = type.element {
                let inner = coder(for: element, aliases: &aliases)
                let array = arrays == .repeated ? "Form::Form.Repeated" : "Form::Form.Array"
                return ("\(array)<\(inner.type)>", "\(array)(\(inner.value))")
            }
            if let pair = type.pair, ["String", "Swift.String"].contains(pair.key.trimmedDescription) {
                let inner = coder(for: pair.value, aliases: &aliases)
                return ("Form::Form.Dictionary<\(inner.type)>", "Form::Form.Dictionary(\(inner.value))")
            }
            let alias = "__Form\(aliases.count)"
            aliases.append(type.trimmedDescription)
            return ("\(alias).Fields", "\(alias).fields")
        }

        func expression(absent index: Int, claimed: [Self], aliases: inout [String]) -> (type: String, value: String) {
            let absent = absent.map { _ in ", absent: __FormSelf.__FormAbsent\(index)\(omitted ? ", omitted: .omitted" : "")" } ?? ""
            let coder = coder(for: type, aliases: &aliases)
            guard !isRemaining else {
                let keys = claimed.filter { !$0.isPrefixed && !$0.isRemaining }.map(\.key).joined(separator: ", ")
                let prefixes = claimed.filter(\.isPrefixed).map(\.key).joined(separator: ", ")
                let claim = "Form::Form.Node.Claim(keys: [\(keys)], prefixes: [\(prefixes)])"
                return (coder.type, "Form::Form.Member(others: \(claim), \(coder.value), absent: __FormSelf.__FormAbsent\(index))")
            }
            guard !isPrefixed else {
                return (coder.type, "Form::Form.Member(prefixed: \(key), \(coder.value), absent: __FormSelf.__FormAbsent\(index))")
            }
            return (coder.type, "Form::Form.Member(\(key), \(coder.value)\(absent))")
        }
    }

    extension AttributeListSyntax {
        func marks(_ name: String) -> Bool {
            contains { element in
                guard case .attribute(let attribute) = element else { return false }
                return attribute.attributeName.as(IdentifierTypeSyntax.self)?.name.text == name
            }
        }
    }
#endif
