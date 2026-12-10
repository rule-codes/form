import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct FormPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        FormMacro.self
    ]
}
