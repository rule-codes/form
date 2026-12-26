public import Coder

extension Map.Coder: Form.Coding
where
    Upstream: Form.Coding,
    Target: Copyable & Escapable,
    Failure == Form.Error
{
    @inlinable
    public var shape: Form.Shape { upstream.shape }
}
