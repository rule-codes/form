#if Macros
    import Coder_Macro_Support
    import SwiftDiagnostics
    import SwiftSyntax
    import SwiftSyntaxBuilder
    import SwiftSyntaxMacros

    public enum Macro {}

    extension Macro: MemberMacro {
        public static func expansion(
            of node: AttributeSyntax,
            providingMembersOf declaration: some DeclGroupSyntax,
            conformingTo protocols: [TypeSyntax],
            in context: some MacroExpansionContext
        ) -> [DeclSyntax] {
            guard let record = declaration.as(StructDeclSyntax.self) else {
                Self.report(Message(text: "@Form codes a struct only"), at: node, in: context)
                return []
            }
            let access = Self.access(of: record, context: context)
            let members = Member.all(
                of: record,
                keys: Self.keys(in: node, context: context),
                nulls: Self.nulls(in: node, context: context),
                arrays: Self.arrays(in: node, context: context),
                omitted: Self.omitted(in: node, context: context)
            )
            Self.diagnose(record, members: members, context: context)
            var types: [String] = []
            let expressions = members.enumerated().map { $1.expression(absent: $0, claimed: members, aliases: &types) }
            let labels = record.labels(for: members.map(\.name))
            let properties = expressions.enumerated().map { "private var member\($0): Form::Form.Member<\($1.type)> { \($1.value) }" }.joined(separator: "\n    ")
            let values = zip(members.indices, labels).map { index, label in
                let label = label.map { ["inout", "var", "let"].contains($0) ? "`\($0)`: " : "\($0): " } ?? ""
                return "\(label)try member\(index).read(from: node)"
            }
            let shapes = members.indices.map { "member\($0).shape(in: &trail)" }.joined(separator: ", ")
            let title = record.name.trimmedDescription.filter { $0 != "`" }
            let writes = members.enumerated().map { "try member\($0).write(output.`\($1.name)`, into: &members)" }.joined(separator: "\n        ")
            var declarations = ["\(access)typealias __FormSelf = Self"]
            declarations += types.enumerated().map { "private typealias __Form\($0) = \($1)" }
            declarations += members.enumerated().compactMap { index, member in
                member.absent.map { "private static var __FormAbsent\(index): \(member.type) { \($0) }" }
            }
            declarations += [
                """
                \(access)struct Fields: Form::Form.Coding {
                    \(properties)

                    \(access)init() {}

                    \(access)var shape: Form::Form.Shape {
                        var trail = Form::Form.Shape.Trail()
                        return shape(in: &trail)
                    }

                    \(access)func shape(in trail: inout Form::Form.Shape.Trail) -> Form::Form.Shape {
                        trail.record(Self.self, named: "\(title)") { \(members.isEmpty ? "_" : "trail") in [\(shapes)] }
                    }

                    \(access)func parse(_ input: inout Form::Form.Node) throws(Form::Form.Error) -> __FormSelf {
                        let \(members.isEmpty ? "_" : "node") = try input.record()
                        return __FormSelf(\(values.joined(separator: ", ")))
                    }

                    \(access)func serialize(_ output: borrowing __FormSelf, into buffer: inout Form::Form.Node) throws(Form::Form.Error) {
                        \(members.isEmpty ? "let" : "var") members: [Form::Form.Node.Member] = []
                        \(writes)
                        buffer = Form::Form.Node(record: members)
                    }
                }
                """,
                "\(access)static var fields: Self.Fields { Self.Fields() }",
            ]
            return declarations.map(Self.declaration)
        }
    }

    extension Macro {
        static func declaration(_ text: String) -> DeclSyntax { "\(raw: text)" }

        static func report(_ message: Message, at node: some SyntaxProtocol, in context: some MacroExpansionContext) {
            context.diagnose(Diagnostic(node: node, message: message))
        }
    }

    extension Macro {
        static func access(of record: StructDeclSyntax, context: some MacroExpansionContext) -> String {
            let levels = ["open", "public", "package", "internal", "fileprivate", "private"]
            var modifiers = record.modifiers
            if !modifiers.contains(where: { levels.contains($0.name.text) }),
                let owner = context.lexicalContext.first?.as(ExtensionDeclSyntax.self)
            {
                modifiers = owner.modifiers
            }
            return modifiers.map(\.name.text).first { $0 == "public" || $0 == "package" }.map { "\($0) " } ?? ""
        }

        static func diagnose(_ record: StructDeclSyntax, members: [Member], context: some MacroExpansionContext) {
            for name in record.unannotated {
                Self.report(Message(text: "@Form codes `\(name.text)` only with its type written"), at: name, in: context)
            }
            for name in record.conditional {
                Self.report(Message(text: "@Form does not code `\(name.text)` inside #if"), at: name, in: context)
            }
            for refusal in Derivation.Refusal.annotations(of: record) {
                Self.report(Message(text: refusal.reason), at: refusal.node, in: context)
            }
            for member in members where !member.others.isEmpty && (member.isPrefixed || member.isRemaining) {
                Self.report(Message(text: "@Form reads no further name on `\(member.name)`, which takes many keys: remove `@Also`"), at: record.name, in: context)
            }
            if members.filter(\.isRemaining).count > 1 {
                Self.report(Message(text: "@Form reads `@Remaining` on one property only"), at: record.name, in: context)
            }
            var named: [String: String] = [:]
            for member in members {
                if let first = named[member.key] {
                    let text = "@Form writes the key \(member.key) for both `\(first)` and `\(member.name)`"
                    Self.report(Message(text: text), at: record.name, in: context)
                }
                named[member.key] = member.name
            }
            for member in members {
                for key in member.others {
                    if let first = named[key] {
                        Self.report(Message(text: "@Form reads the key \(key) for both `\(first)` and `\(member.name)`"), at: record.name, in: context)
                    }
                    named[key] = member.name
                }
            }
        }
    }

    extension Macro {
        static func keys(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Keys {
            switch node.option("keys") {
            case nil, "declared": return .declared
            case "snake": return .snake

            case let other?:
                Self.report(Message(text: "@Form reads `keys:` only as `.declared` or `.snake`, not `\(other)`"), at: node, in: context)
                return .declared
            }
        }

        static func omitted(in node: AttributeSyntax, context: some MacroExpansionContext) -> Bool {
            switch node.option("absent") {
            case nil, "written": return false
            case "omitted": return true

            case let other?:
                Self.report(Message(text: "@Form reads `absent:` only as `.written` or `.omitted`, not `\(other)`"), at: node, in: context)
                return false
            }
        }

        static func arrays(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Arrays {
            switch node.option("arrays") {
            case nil, "indexed": return .indexed
            case "repeated": return .repeated

            case let other?:
                Self.report(Message(text: "@Form reads `arrays:` only as `.indexed` or `.repeated`, not `\(other)`"), at: node, in: context)
                return .indexed
            }
        }

        static func nulls(in node: AttributeSyntax, context: some MacroExpansionContext) -> Member.Nulls {
            switch node.option("nulls") {
            case nil, "omitted": return .omitted
            case "written": return .written

            case let other?:
                Self.report(Message(text: "@Form reads `nulls:` only as `.written` or `.omitted`, not `\(other)`"), at: node, in: context)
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
        ) -> [ExtensionDeclSyntax] {
            guard declaration.is(StructDeclSyntax.self), !protocols.isEmpty else { return [] }
            return [Self.declaration("extension \(type.trimmed): Form::Form.Coded {}")].compactMap { $0.as(ExtensionDeclSyntax.self) }
        }
    }

    extension Macro {
        public static var formatMode: FormatMode { .disabled }
    }
#endif
