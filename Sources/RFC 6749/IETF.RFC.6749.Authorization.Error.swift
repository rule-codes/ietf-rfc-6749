extension IETF.RFC.`6749`.Authorization {

    public struct Error: Swift::Error, Hashable, Sendable {

        public let code: Code

        public let description: String?

        public let uri: IETF.RFC.`3986`.URI?

        public let state: IETF.RFC.`6749`.State?

        public init(
            code: Code,
            description: String? = nil,
            uri: IETF.RFC.`3986`.URI? = nil,
            state: IETF.RFC.`6749`.State? = nil
        ) throws(IETF.RFC.`6749`.Error) {
            if let description {
                try IETF.RFC.`6749`.Grammar.check(
                    description,
                    parameter: "error_description",
                    grammar: "NQSCHAR",
                    IETF.RFC.`6749`.Grammar.isNQSCHAR
                )
            }
            self.code = code
            self.description = description
            self.uri = uri
            self.state = state
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Error {

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [IETF.RFC.`6749`.Parameter(name: "error", value: code.rawValue)]
        if let description {
            parameters.append(.init(name: "error_description", value: description))
        }
        if let uri {
            parameters.append(.init(name: "error_uri", value: uri.value))
        }
        if let state {
            parameters.append(.init(name: "state", value: state.rawValue))
        }
        return parameters
    }

    public var query: String {
        IETF.RFC.`6749`.Form.encode(parameters)
    }
}
