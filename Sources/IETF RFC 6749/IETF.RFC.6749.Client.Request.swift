extension IETF.RFC.`6749`.Client {

    public struct Request: Hashable, Sendable {

        public let scope: IETF.RFC.`6749`.Scope?

        public let clientID: IETF.RFC.`6749`.Client.Identifier?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            scope: IETF.RFC.`6749`.Scope? = nil,
            clientID: IETF.RFC.`6749`.Client.Identifier? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Form.check(extensions: extensions, against: Self.names)
            self.scope = scope
            self.clientID = clientID
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`6749`.Client.Request {

    static let names: Set<String> = ["grant_type", "scope", "client_id"]

    public static let contentType = "application/x-www-form-urlencoded"

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [
            IETF.RFC.`6749`.Authorization.Grant.Kind.clientCredentials.parameter("grant_type")
        ]
        if let scope {
            parameters.append(scope.parameter("scope"))
        }
        if let clientID {
            parameters.append(clientID.parameter("client_id"))
        }
        return parameters + extensions
    }

    public var body: String {
        IETF.RFC.`6749`.Form.encode(parameters)
    }

    public func body(
        authenticating password: IETF.RFC.`6749`.Client.Password
    ) throws(IETF.RFC.`6749`.Error) -> String {
        IETF.RFC.`6749`.Form.encode(try password.joined(to: parameters))
    }

    public init(body: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`6749`.Form(decoding: body, defined: Self.names)
        let grantType = try form.required("grant_type")
        guard grantType == IETF.RFC.`6749`.Authorization.Grant.Kind.clientCredentials.rawValue else {
            throw .unsupportedGrantType(try IETF.RFC.`6749`.Authorization.Grant.Kind(grantType))
        }
        try self.init(
            scope: form.defined["scope"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Scope(value)
            },
            clientID: form.defined["client_id"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Client.Identifier(value)
            },
            extensions: form.extensions
        )
    }
}
