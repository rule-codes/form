#if JSON
    import Form
    import JSON

    extension Form.Node {

        init(_ json: JSON::JSON, as shape: Form.Shape, lists: Form.Arrays, definitions: [String: Form.Shape]) throws(JSON::JSON.Error) {
            guard !json.isNull else {
                self = shape.isRemovable ? .value("") : .empty
                return
            }
            switch shape {
            case .any: self = try Self(json, lists: lists)

            case .optional(let wrapped), .removable(let wrapped), .named(_, let wrapped):
                self = try Self(json, as: wrapped, lists: lists, definitions: definitions)

            case .reference(let name):
                self = try Self(json, as: definitions[name] ?? .any, lists: lists, definitions: definitions)

            case .scalar(let kind):
                guard kind.fits(json), let text = Self.text(json) else { throw .typeMismatch(expected: "\(kind)", got: json.serialize()) }
                self = .value(text)

            case .dictionary(let value):
                guard let members = json.object else { throw .typeMismatch(expected: "object", got: json.serialize()) }
                self = .init(record: try members.map { key, json throws(JSON::JSON.Error) in Member(key: key, node: try Self(json, as: value, lists: lists, definitions: definitions)) })

            case .array(let element, let layout):
                guard let elements = json.array else { throw .typeMismatch(expected: "array", got: json.serialize()) }
                self = try Self(try elements.map { json throws(JSON::JSON.Error) in try Self(json, as: element, lists: lists, definitions: definitions) }, in: layout)

            case .record(let members):
                guard let object = json.object else { throw .typeMismatch(expected: "object", got: json.serialize()) }
                self = try Self(object.map { ($0.key, $0.value) }, as: members, lists: lists, definitions: definitions)
            }
        }

        private init(
            _ object: [(key: String, value: JSON::JSON)],
            as members: [Form.Shape.Member],
            lists: Form.Arrays,
            definitions: [String: Form.Shape]
        ) throws(JSON::JSON.Error) {
            let taken = Set(members.compactMap(\.place.key))
            let others = object.filter { !taken.contains($0.key) }.map { ($0.key, $0.value) }
            var written: [Member] = []
            let given = [String: JSON::JSON](object.map { ($0.key, $0.value) }, uniquingKeysWith: { _, last in last })
            for member in members {
                let json: JSON::JSON
                if let key = member.place.key {
                    guard let given = given[key], !given.isNull || member.shape.isRemovable else {
                        guard !member.isRequired else { throw .missingKey(key) }
                        continue
                    }
                    json = given
                } else {
                    json = .object(others)
                }
                let child = try Self(json, as: member.shape, lists: lists, definitions: definitions)
                guard child != .empty else { continue }
                do throws(Form.Error) {
                    try member.place.write(child, into: &written)
                } catch {
                    throw JSON::JSON.Error(error)
                }
            }
            self = .init(record: written)
        }

        private init(_ nodes: [Self], in layout: Form.Shape.Layout) throws(JSON::JSON.Error) {
            switch layout {
            case .indexed: self = .init(record: nodes.enumerated().map { Member(key: "\($0)", node: $1) })

            case .repeated:
                let texts = try Self.texts(nodes)
                self = texts.count > 1 ? .values(texts) : texts.first.map(Self.value) ?? .empty

            case .joined(let separator):
                let texts = try Self.texts(nodes)
                self = texts.isEmpty ? .empty : .value(texts.joined(separator: separator))

            case .numbered(let name):
                guard !nodes.isEmpty else {
                    self = .value("")
                    return
                }
                var numbered: [Member] = []
                numbered.reserveCapacity(nodes.count)
                for index in nodes.indices { numbered.append(Member(key: "\(index + 1)", node: nodes[index])) }
                self = name.map { .members([Member(key: $0, node: .members(numbered))]) } ?? .members(numbered)
            }
        }

        private init(_ json: JSON::JSON, lists: Form.Arrays) throws(JSON::JSON.Error) {
            if let members = json.object {
                self = .init(record: try members.map { key, json throws(JSON::JSON.Error) in Member(key: key, node: try Self(json, as: .any, lists: lists, definitions: [:])) })
            } else if let elements = json.array {
                let nodes = try elements.map { json throws(JSON::JSON.Error) in try Self(json, as: .any, lists: lists, definitions: [:]) }
                self = try Self(nodes, in: lists == .indexed ? .indexed : .repeated)
            } else {
                self = Self.text(json).map(Self.value) ?? .empty
            }
        }

        private static func text(_ json: JSON::JSON) -> String? {
            if let text = json.value.string { return text }
            return json.isNumber || json.isBool ? json.serialize() : nil
        }

        private static func texts(_ nodes: [Self]) throws(JSON::JSON.Error) -> [String] {
            try nodes.map { node throws(JSON::JSON.Error) in
                guard case .value(let text) = node else { throw .typeMismatch(expected: "a list of single values", got: "a list of records or lists") }
                return text
            }
        }
    }

    extension Form.Node {

        func json(as shape: Form.Shape, definitions: [String: Form.Shape]) throws(JSON::JSON.Error) -> JSON::JSON {
            switch shape {
            case .any: return json
            case .optional(let wrapped): return self == .empty ? .null : try json(as: wrapped, definitions: definitions)
            case .named(_, let shape): return try json(as: shape, definitions: definitions)
            case .reference(let name): return try json(as: definitions[name] ?? .any, definitions: definitions)
            case .removable(let wrapped): return self == .value("") ? .null : try json(as: wrapped, definitions: definitions)

            case .scalar(let kind):
                guard case .value(let text) = self else { return self == .empty ? .null : json }
                return kind == .text ? .string(text) : try JSON::JSON.parse(text)

            case .dictionary(let value):
                return .object(try children.map { member throws(JSON::JSON.Error) in (member.key, try member.node.json(as: value, definitions: definitions)) })

            case .array(let element, let layout):
                return .array(try elements(in: layout).map { node throws(JSON::JSON.Error) in try node.json(as: element, definitions: definitions) })

            case .record(let members):
                var written: [(String, JSON::JSON)] = []
                for member in members {
                    let child = member.place.read(from: self)
                    guard child != .empty || member.isRequired else { continue }
                    let json = try child.json(as: member.shape, definitions: definitions)
                    if let key = member.place.key { written.append((key, json)) } else { written += (json.object ?? []).map { ($0.key, $0.value) } }
                }
                return .object(written)
            }
        }

        private var json: JSON::JSON {
            switch self {
            case .empty: .null
            case .value(let text): .string(text)
            case .values(let texts): .array(texts.map(JSON::JSON.string))
            case .members(let members): .object(members.map { ($0.key, $0.node.json) })
            }
        }

        private var children: [Member] {
            guard case .members(let members) = self else { return [] }
            return members
        }

        private func elements(in layout: Form.Shape.Layout) -> [Self] {
            switch (layout, self) {
            case (.numbered(let name?), _): self[name].children.map(\.node)
            case (.joined(let separator), .value(let text)): text.split(separator: separator).map { .value(String($0)) }
            case (.repeated, .value): [self]
            case (.repeated, .values(let texts)): texts.map(Self.value)
            case (_, _): children.map(\.node)
            }
        }
    }
#endif
