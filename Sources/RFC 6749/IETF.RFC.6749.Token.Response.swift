extension IETF.RFC.`6749`.Token {

    public struct Response: Hashable, Sendable {

        public let accessToken: Access

        public let tokenType: Kind

        public let expiresIn: Duration?

        public let refreshToken: Refresh?

        public let scope: IETF.RFC.`6749`.Scope?

        public let extensions: IETF.RFC.`8259`.Object

        public init(
            accessToken: Access,
            tokenType: Kind,
            expiresIn: Duration? = nil,
            refreshToken: Refresh? = nil,
            scope: IETF.RFC.`6749`.Scope? = nil,
            extensions: IETF.RFC.`8259`.Object = [:]
        ) throws(IETF.RFC.`6749`.Error) {
            for key in extensions.keys where Self.names.contains(key) {
                throw .repeatedParameter(key)
            }
            if let expiresIn {
                guard expiresIn >= .zero, expiresIn.components.attoseconds == 0 else {
                    throw .invalidParameter("expires_in", reason: "must be a whole number of seconds, not negative")
                }
            }
            self.accessToken = accessToken
            self.tokenType = tokenType
            self.expiresIn = expiresIn
            self.refreshToken = refreshToken
            self.scope = scope
            self.extensions = extensions
        }
    }
}

extension IETF.RFC.`6749`.Token.Response {

    static let names: Set<String> = ["access_token", "token_type", "expires_in", "refresh_token", "scope"]

    public static let contentType = "application/json;charset=UTF-8"

    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = [
            "access_token": .string(accessToken.rawValue),
            "token_type": .string(tokenType.rawValue),
        ]
        if let expiresIn {
            object["expires_in"] = .number(IETF.RFC.`8259`.Number(Int(expiresIn.components.seconds)))
        }
        if let refreshToken {
            object["refresh_token"] = .string(refreshToken.rawValue)
        }
        if let scope {
            object["scope"] = .string(scope.rawValue)
        }
        for (key, value) in extensions {
            object[key] = value
        }
        return object
    }

    public func encoded() -> [UInt8] {
        IETF.RFC.`6749`.JSON.encode(json)
    }

    public init(json object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`6749`.Error) {
        typealias JSON = IETF.RFC.`6749`.JSON
        var expiresIn: Duration?
        if let value = object["expires_in"], !value.isNull {
            guard let seconds = value.number?.int64, seconds >= 0 else {
                throw .invalidParameter("expires_in", reason: "must be a JSON integer, not negative")
            }
            expiresIn = .seconds(seconds)
        }
        try self.init(
            accessToken: IETF.RFC.`6749`.Token.Access(JSON.required(object, "access_token")),
            tokenType: IETF.RFC.`6749`.Token.Kind(JSON.required(object, "token_type")),
            expiresIn: expiresIn,
            refreshToken: JSON.string(object, "refresh_token").map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Token.Refresh(value)
            },
            scope: JSON.string(object, "scope").map { value throws(IETF.RFC.`6749`.Error) in
                try IETF.RFC.`6749`.Scope(value)
            },
            extensions: IETF.RFC.`8259`.Object(object.filter { !Self.names.contains($0.key) })
        )
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(IETF.RFC.`6749`.Error) {
        try self.init(json: IETF.RFC.`6749`.JSON.object(decoding: bytes))
    }
}
