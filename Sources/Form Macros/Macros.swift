#if Macros
    public import Coder
    import Form

    @attached(member, names: named(Fields), named(fields))
    @attached(extension, conformances: Form.Coded)
    public macro Form(keys: Coder.Keys = .declared, nulls: Coder.Nulls = .omitted) =
        #externalMacro(
            module: "Form_Macros_Implementation",
            type: "Macro"
        )
#endif
