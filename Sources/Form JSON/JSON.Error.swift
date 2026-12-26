#if JSON
    import Form
    import JSON

    extension JSON::JSON.Error {

        init(_ error: Form.Error) {
            switch error {
            case .missing(let path): self = .missingKey(path.joined(separator: "."))
            case .invalid(_, let value, let expected): self = .typeMismatch(expected: expected, got: value)
            case .shape(let path, let expected): self = .typeMismatch(expected: expected, got: path.joined(separator: "."))
            case .repeated(let name): self = .typeMismatch(expected: "one value of \(name)", got: "more")
            }
        }
    }
#endif
