#if Macros
    import Coder_Macro_Support
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacros

    @frozen
    public enum Macro {}

    extension Macro: MemberMacro {
        public static func expansion(
            of node: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            guard let record = declaration.as(StructDeclSyntax.self) else {
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Form codes a struct only")))
                return []
            }
            let arguments = record.genericParameterClause.map { "<" + $0.parameters.map(\.name.text).joined(separator: ", ") + ">" } ?? ""
            let bare = record.name.trimmedDescription
            let name = (["Fields", "Input", "Output", "Buffer", "Failure"].contains(bare) ? context.owners : []).map { $0 + "." }.joined() + bare + arguments
            let access = record.modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
            let members = Member.all(
                of: record,
                qualified: name,
                keys: Self.keys(in: node, context: context),
                nulls: Self.nulls(in: node, context: context),
                arrays: Self.arrays(in: node, context: context),
                omitted: Self.omitted(in: node, context: context)
            )
            let list = members.map(\.expression).joined(separator: ",\n")
            let labels = record.labels(for: members.map(\.name))
            let values = members.indices.map { "\(labels[$0].map { "\($0): " } ?? "")output\(members.count == 1 ? "" : ".\($0)")" }
            let outputs = members.map { "output.\($0.name)" }
            let tuple = outputs.count == 1 ? outputs[0] : "(\(outputs.joined(separator: ", ")))"
            return [
                """
                \(raw: access)struct Fields: Form.Coding {
                    \(raw: access)let record = Form.Record(
                        \(raw: list)
                    )

                    \(raw: access)init() {}

                    \(raw: access)func parse(_ input: inout Form.Node) throws(Form.Error) -> \(raw: name) {
                        \(raw: members.isEmpty ? "_" : "let output") = try record.parse(&input)
                        return \(raw: name)(\(raw: values.joined(separator: ", ")))
                    }

                    \(raw: access)func serialize(_ output: borrowing \(raw: name), into buffer: inout Form.Node) throws(Form.Error) {
                        try record.serialize(\(raw: tuple), into: &buffer)
                    }
                }
                """,
                "\(raw: access)static var fields: Self.Fields { Self.Fields() }",
            ]
        }
    }

    extension Macro {
        static func keys(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Keys {
            switch node.option("keys") {
            case nil, "declared": return .declared
            case "snake": return .snake

            case let other?:
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Form reads `keys:` only as `.declared` or `.snake`, not `\(other)`")))
                return .declared
            }
        }

        static func omitted(in node: AttributeSyntax, context: some MacroExpansionContext) -> Bool {
            switch node.option("absent") {
            case nil, "written": return false
            case "omitted": return true

            case let other?:
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Form reads `absent:` only as `.written` or `.omitted`, not `\(other)`")))
                return false
            }
        }

        static func arrays(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Arrays {
            switch node.option("arrays") {
            case nil, "indexed": return .indexed
            case "repeated": return .repeated

            case let other?:
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Form reads `arrays:` only as `.indexed` or `.repeated`, not `\(other)`")))
                return .indexed
            }
        }

        static func nulls(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Nulls {
            switch node.option("nulls") {
            case nil, "omitted": return .omitted
            case "written": return .written

            case let other?:
                context.diagnose(Diagnostic(node: node, message: Message(text: "@Form reads `nulls:` only as `.written` or `.omitted`, not `\(other)`")))
                return .omitted
            }
        }
    }

    extension Macro: ExtensionMacro {
        public static func expansion(
            of node: AttributeSyntax,
            attachedTo declaration: some DeclGroupSyntax,
            providingExtensionsOf type: some TypeSyntaxProtocol,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) throws -> [ExtensionDeclSyntax] {
            guard declaration.is(StructDeclSyntax.self), !protocols.isEmpty else { return [] }
            return [try ExtensionDeclSyntax("extension \(type.trimmed): Form.Coded {}")]
        }
    }
#endif
