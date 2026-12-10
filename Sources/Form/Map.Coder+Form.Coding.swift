public import Coder

extension Map.Coder: Form.Coding
where
    Upstream: Form.Coding,
    Target: Copyable & Escapable,
    Failure == Form.Error
{}
