#if JSON
    import Form

    extension Form.Node.Place {

        var key: String? {
            switch self {
            case .named(let key), .prefixed(let key): key
            case .others: nil
            }
        }
    }
#endif
