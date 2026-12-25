#if Macros
    public import Coder
    public import Form

    @attached(member, names: arbitrary)
    @attached(extension, conformances: Form.Coded)
    public macro Form(keys: Coder.Keys = .declared, nulls: Coder.Nulls = .omitted, arrays: Form.Arrays = .indexed, absent: Form.Absent = .written) =
        #externalMacro(
            module: "Form_Macros_Implementation",
            type: "Macro"
        )

    @attached(peer)
    public macro Remaining() =
        #externalMacro(
            module: "Form_Macros_Implementation",
            type: "Remaining"
        )

    @attached(peer)
    public macro Prefixed(_ prefix: String) =
        #externalMacro(
            module: "Form_Macros_Implementation",
            type: "Prefixed"
        )
#endif
