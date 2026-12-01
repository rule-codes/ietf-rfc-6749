extension IETF.RFC.`6749`.Authorization {

    public struct Request: Hashable, Sendable {

        public let clientID: IETF.RFC.`6749`.Client.Identifier

        public let redirectURI: IETF.RFC.`3986`.URI?

        public let scope: IETF.RFC.`6749`.Scope?

        public let state: IETF.RFC.`6749`.State?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            clientID: IETF.RFC.`6749`.Client.Identifier,
            redirectURI: IETF.RFC.`3986`.URI? = nil,
            scope: IETF.RFC.`6749`.Scope? = nil,
            state: IETF.RFC.`6749`.State? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Form.check(extensions: extensions, against: Self.names)
            self.clientID = clientID
            self.redirectURI = try redirectURI.map { uri throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.redirectURI(uri)
            }
            self.scope = scope
            self.state = state
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Request {

    static let names: Set<String> = ["response_type", "client_id", "redirect_uri", "scope", "state"]

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [
            IETF.RFC.`6749`.Parameter(name: "response_type", value: "code"),
            IETF.RFC.`6749`.Parameter(name: "client_id", value: clientID.rawValue),
        ]
        if let redirectURI {
            parameters.append(.init(name: "redirect_uri", value: redirectURI.value))
        }
        if let scope {
            parameters.append(.init(name: "scope", value: scope.rawValue))
        }
        if let state {
            parameters.append(.init(name: "state", value: state.rawValue))
        }
        return parameters + extensions
    }

    public var query: String {
        IETF.RFC.`6749`.Form.encode(parameters)
    }

    public func uri(endpoint: IETF.RFC.`3986`.URI) -> IETF.RFC.`3986`.URI {
        let base = endpoint.fragment == nil ? endpoint : endpoint.settingFragment(nil)
        let separator = base.query.map { $0.rawValue.isEmpty ? "" : "&" } ?? "?"
        return IETF.RFC.`3986`.URI(unchecked: base.value + separator + query)
    }
}

extension IETF.RFC.`6749`.Authorization.Request {

    public init(query: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`6749`.Form(decoding: query, defined: Self.names)
        let responseType = try form.required("response_type")
        guard responseType == "code" else {
            throw .invalidParameter("response_type", reason: "must be 'code', found '\(responseType)'")
        }
        try self.init(
            clientID: IETF.RFC.`6749`.Client.Identifier(form.required("client_id")),
            redirectURI: form.defined["redirect_uri"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.uri(value, parameter: "redirect_uri")
            },
            scope: form.defined["scope"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Scope(value)
            },
            state: form.defined["state"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.State(value)
            },
            extensions: form.extensions
        )
    }

    public init(uri: IETF.RFC.`3986`.URI) throws(IETF.RFC.`6749`.Error) {
        try self.init(query: uri.query?.rawValue ?? "")
    }
}
