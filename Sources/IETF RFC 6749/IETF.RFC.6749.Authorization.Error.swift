extension IETF.RFC.`6749`.Authorization {

    public struct Error: Swift::Error, Hashable {

        public let code: Code

        public let description: String?

        public let uri: IETF.RFC.`3986`.URI?

        public let state: IETF.RFC.`6749`.State?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            code: Code,
            description: String? = nil,
            uri: IETF.RFC.`3986`.URI? = nil,
            state: IETF.RFC.`6749`.State? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            if let description {
                try IETF.RFC.`6749`.Grammar.check(
                    description,
                    parameter: "error_description",
                    grammar: "NQSCHAR",
                    IETF.RFC.`6749`.Grammar.isNQSCHAR
                )
            }
            try IETF.RFC.`6749`.Form.check(
                extensions: extensions,
                against: IETF.RFC.`6749`.Authorization.Response.names
            )
            self.code = code
            self.description = description
            self.uri = uri
            self.state = state
            self.extensions = extensions
        }

        init(__unchecked code: Code, state: IETF.RFC.`6749`.State?) {
            self.code = code
            self.description = nil
            self.uri = nil
            self.state = state
            self.extensions = []
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Error {

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [code.parameter("error")]
        if let description {
            parameters.append(.init(name: "error_description", value: description))
        }
        if let uri {
            parameters.append(.init(name: "error_uri", value: uri.value))
        }
        if let state {
            parameters.append(state.parameter("state"))
        }
        return parameters + extensions
    }

    public var query: String {
        IETF.RFC.`6749`.Form.encode(parameters)
    }

    public func uri(redirect: IETF.RFC.`3986`.URI) -> IETF.RFC.`3986`.URI {
        IETF.RFC.`6749`.Form.append(parameters, to: redirect)
    }
}
