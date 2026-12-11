public import Cardinal
public import Coder

extension Cardinal: Form.Coded {

    @inlinable
    public static var fields: Map<UInt, Cardinal, Form.Error>.Coder<Form.Scalar<UInt>> {
        Form.Scalar<UInt>().map(to: { Cardinal($0) }, from: { UInt($0) })
    }
}
