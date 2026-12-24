extension IETF.RFC.`6749`.Authorization.Grant {

    public struct Kind: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.reference(rawValue, parameter: "grant_type")
            self.rawValue = rawValue
        }

        init(__unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Grant.Kind {

    public static let authorizationCode = Self(__unchecked: "authorization_code")

    public static let clientCredentials = Self(__unchecked: "client_credentials")

    public static let refreshToken = Self(__unchecked: "refresh_token")
}

extension IETF.RFC.`6749`.Authorization.Grant.Kind {

    public init(body: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`6749`.Form(decoding: body, defined: ["grant_type"])
        try self.init(form.required("grant_type"))
    }
}

extension IETF.RFC.`6749`.Authorization.Grant.Kind {

    func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }

    func isWritten(as text: String) -> Bool {
        rawValue == text
    }
}

extension IETF.RFC.`6749`.Authorization.Grant.Kind: CustomStringConvertible {
    public var description: String { rawValue }
}
