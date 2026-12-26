public import Coder

extension Map.Coder: Form.Coding
where
    Upstream: Form.Coding,
    Target: Copyable & Escapable,
    Failure == Form.Error
{
    @inlinable
    public var shape: Form.Shape {
        var trail = Form.Shape.Trail()
        return shape(in: &trail)
    }

    @inlinable
    public func shape(in trail: inout Form.Shape.Trail) -> Form.Shape { upstream.shape(in: &trail) }
}
