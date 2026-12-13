#if Macros
    import SwiftDiagnostics

    extension Macro {
        struct Message {
            let text: String
        }
    }

    extension Macro.Message: DiagnosticMessage {
        var message: String { text }
        var diagnosticID: MessageID { MessageID(domain: "Form", id: "Form") }
        var severity: DiagnosticSeverity { .error }
    }
#endif
