import SwiftDiagnostics

extension FormMacro {
    struct Message {
        let text: String
    }
}

extension FormMacro.Message: DiagnosticMessage {
    var message: String { text }
    var diagnosticID: MessageID { MessageID(domain: "Form", id: "Form") }
    var severity: DiagnosticSeverity { .error }
}
