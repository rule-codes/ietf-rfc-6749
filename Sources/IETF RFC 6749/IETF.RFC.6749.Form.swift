internal import WHATWG_URL_Form_Encoding

extension IETF.RFC.`6749` {

    struct Form {

        var defined: [String: String]

        var extensions: [IETF.RFC.`6749`.Parameter]
    }
}

extension IETF.RFC.`6749`.Form {

    static func encode(_ parameters: [IETF.RFC.`6749`.Parameter]) -> String {
        WHATWG.Form_URL_Encoded.serialize(parameters.map { ($0.name, $0.value) })
    }

    static func encode(_ value: String) -> String {
        WHATWG.Form_URL_Encoded.PercentEncoding.encode(value, space: .plus)
    }

    static func decode(_ value: String) -> String {
        WHATWG.Form_URL_Encoded.PercentEncoding.decode(keepingInvalidEscapes: value, space: .plus)
    }

    init(
        decoding text: String,
        defined names: Set<String>
    ) throws(IETF.RFC.`6749`.Error) {
        var defined: [String: String] = [:]
        var extensions: [IETF.RFC.`6749`.Parameter] = []
        for (name, value) in WHATWG.Form_URL_Encoded.parse(text) where !value.isEmpty {
            if names.contains(name) {
                guard defined[name] == nil else { throw .repeatedParameter(name) }
                defined[name] = value
            } else if IETF.RFC.`6749`.Grammar.isName(name) {
                extensions.append(IETF.RFC.`6749`.Parameter(name: name, value: value))
            }
        }
        self.init(defined: defined, extensions: extensions)
    }

    func required(_ name: String) throws(IETF.RFC.`6749`.Error) -> String {
        guard let value = defined[name] else { throw .missingParameter(name) }
        return value
    }

    static func check(
        extensions: [IETF.RFC.`6749`.Parameter],
        against names: Set<String>
    ) throws(IETF.RFC.`6749`.Error) {
        for parameter in extensions {
            guard !names.contains(parameter.name) else { throw .repeatedParameter(parameter.name) }
            try IETF.RFC.`6749`.Grammar.name(parameter.name)
        }
    }
}
