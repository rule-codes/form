public import Coder

extension Form {

    public typealias Converted<Conversion: Coder::Coder.Conversion> = Map<Conversion.Coded, Conversion.Value, Form.Error>.Coder<Conversion.Coded.Fields>
    where Conversion.Coded: Form.Coded
}
