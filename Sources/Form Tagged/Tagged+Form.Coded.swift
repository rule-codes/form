#if Tagged
    public import Coder
    public import Form
    public import Tagged

    extension Tagged: Form.Coded where Tag: ~Copyable & ~Escapable, Underlying: Form.Coded {

        @inlinable
        public static var fields: Map<Underlying, Tagged<Tag, Underlying>, Form.Error>.Coder<Underlying.Fields> {
            Underlying.fields.map(to: { Tagged($0) }, from: { $0.underlying })
        }
    }
#endif
