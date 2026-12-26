#if JSON
    import Form

    extension Form.Shape {

        var isRemovable: Bool {
            switch self {
            case .removable: true
            case .optional(let wrapped): wrapped.isRemovable
            default: false
            }
        }
    }
#endif
