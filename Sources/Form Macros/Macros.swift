#if Macros
    public import Coder
    public import Form

    @attached(member, names: named(Fields), named(fields))
    @attached(extension, conformances: Form.Coded)
    public macro Form(keys: Coder.Keys = .declared, nulls: Coder.Nulls = .omitted, arrays: Form.Arrays = .indexed, absent: Form.Absent = .written) =
        #externalMacro(
            module: "Form_Macros_Implementation",
            type: "Macro"
        )
#endif
