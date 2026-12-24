extension IETF.RFC.`6749`.Token {

    public struct Request: Hashable, Sendable {

        public let code: IETF.RFC.`6749`.Authorization.Code

        public let redirectURI: IETF.RFC.`3986`.URI?

        public let clientID: IETF.RFC.`6749`.Client.Identifier?

        public let extensions: [IETF.RFC.`6749`.Parameter]

        public init(
            code: IETF.RFC.`6749`.Authorization.Code,
            redirectURI: IETF.RFC.`3986`.URI? = nil,
            clientID: IETF.RFC.`6749`.Client.Identifier? = nil,
            extensions: [IETF.RFC.`6749`.Parameter] = []
        ) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Form.check(extensions: extensions, against: Self.names)
            self.code = code
            self.redirectURI = try redirectURI.map { uri throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.redirectURI(uri)
            }
            self.clientID = clientID
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`6749`.Token.Request {

    static let names: Set<String> = ["grant_type", "code", "redirect_uri", "client_id"]

    public static let contentType = "application/x-www-form-urlencoded"

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        var parameters = [
            IETF.RFC.`6749`.Authorization.Grant.Kind.authorizationCode.parameter("grant_type"),
            code.parameter("code"),
        ]
        if let redirectURI {
            parameters.append(.init(name: "redirect_uri", value: redirectURI.value))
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
        guard grantType == IETF.RFC.`6749`.Authorization.Grant.Kind.authorizationCode.rawValue else {
            throw .unsupportedGrantType(try IETF.RFC.`6749`.Authorization.Grant.Kind(grantType))
        }
        try self.init(
            code: IETF.RFC.`6749`.Authorization.Code(form.required("code")),
            redirectURI: form.defined["redirect_uri"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Grammar.uri(value, parameter: "redirect_uri")
            },
            clientID: form.defined["client_id"].map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Client.Identifier(value)
            },
            extensions: form.extensions
        )
    }
}
