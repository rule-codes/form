#if JSON
    import Form
    import JSON

    extension Form.Shape.Kind {

        func fits(_ json: JSON::JSON) -> Bool {
            switch self {
            case .text: json.isString
            case .boolean: json.isBool
            case .integer, .number: json.isNumber
            }
        }
    }
#endif
