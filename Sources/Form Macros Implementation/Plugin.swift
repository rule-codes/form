#if Macros
    import SwiftCompilerPlugin
    import SwiftSyntaxMacros

    @main
    struct Plugin: CompilerPlugin {
        let providingMacros: [any SwiftSyntaxMacros.Macro.Type] = [
            Macro.self,
            Prefixed.self,
            Remaining.self,
        ]
    }
#else
    @main enum Plugin {}

    extension Plugin {
        static func main() {}
    }
#endif
