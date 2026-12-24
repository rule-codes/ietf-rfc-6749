extension IETF.RFC.`6749`.Authorization {

    public struct Response: Hashable, Sendable {

        public let code: Code

        public let state: IETF.RFC.`6749`.State?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            code: Code,
            state: IETF.RFC.`6749`.State? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Form.check(extensions: extensions, against: Self.names)
            self.code = code
            self.state = state
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Response {

    static let names: Set<String> = ["code", "state", "error", "error_description", "error_uri"]

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [code.parameter("code")]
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
