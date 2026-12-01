extension IETF.RFC.`6749`.Client {

    public struct Password: Hashable, Sendable {

        public let identifier: Identifier

        public let secret: Secret

        public init(identifier: Identifier, secret: Secret) {
            self.identifier = identifier
            self.secret = secret
        }
    }
}

extension IETF.RFC.`6749`.Client.Password {

    public var basic: IETF.RFC.`7617`.Basic {
        let userID = IETF.RFC.`6749`.Form.encode(identifier.rawValue)
        let password = IETF.RFC.`6749`.Form.encode(secret.rawValue)
        do throws(IETF.RFC.`7617`.Basic.Error) {
            return try IETF.RFC.`7617`.Basic(userID: userID, password: password)
        } catch {
            preconditionFailure("A form-encoded client identifier never holds a colon: \(error)")
        }
    }

    public func authorizationHeaderValue() -> String {
        basic.authorizationHeaderValue()
    }

    public init(basic: IETF.RFC.`7617`.Basic) throws(IETF.RFC.`6749`.Error) {
        self.init(
            identifier: try IETF.RFC.`6749`.Client.Identifier(IETF.RFC.`6749`.Form.decode(basic.userID)),
            secret: try IETF.RFC.`6749`.Client.Secret(IETF.RFC.`6749`.Form.decode(basic.password))
        )
    }

    public var parameters: [IETF.RFC.`6749`.Parameter] {
        [
            IETF.RFC.`6749`.Parameter(name: "client_id", value: identifier.rawValue),
            IETF.RFC.`6749`.Parameter(name: "client_secret", value: secret.rawValue),
        ]
    }
}
