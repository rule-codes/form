public import Coder

extension Map.Coder where Source: Form.Coded, Target: Copyable & Escapable, Upstream == Source.Fields, Failure == Form.Error {

    @inlinable
    public init<Conversion: Coder::Coder.Conversion>(_ conversion: Conversion.Type)
    where Conversion.Coded == Source, Conversion.Value == Target {
        self.init(
            upstream: Source.fields,
            forward: { (coded: consuming Source) throws(Form.Error) in
                do throws(Coder::Coder.Refusal) {
                    return try Conversion.value(coded)
                } catch {
                    throw .invalid(path: [], value: error.found, expected: error.expected)
                }
            },
            backward: { (value: borrowing Target) throws(Form.Error) in Conversion.coded(copy value) }
        )
    }
}
