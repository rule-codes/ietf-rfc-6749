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
        do throws(IETF.RFC.`7617`.Basic.Error) {
            return try IETF.RFC.`7617`.Basic(userID: identifier.formEncoded, password: secret.formEncoded)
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
            identifier.parameter("client_id"),
            secret.parameter("client_secret"),
        ]
    }
}

extension IETF.RFC.`6749`.Client.Password {

    public init?(body: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`6749`.Form(decoding: body, defined: Self.names)
        guard let secret = form.defined["client_secret"] else { return nil }
        self.init(
            identifier: try IETF.RFC.`6749`.Client.Identifier(form.required("client_id")),
            secret: try IETF.RFC.`6749`.Client.Secret(secret)
        )
    }

    static let names: Set<String> = ["client_id", "client_secret"]

    func joined(
        to request: [IETF.RFC.`6749`.Parameter]
    ) throws(IETF.RFC.`6749`.Error) -> [IETF.RFC.`6749`.Parameter] {
        var namesClient = false
        for parameter in request {
            switch parameter.name {
            case "client_id" where parameter == identifier.parameter("client_id"): namesClient = true
            case "client_id", "client_secret": throw .repeatedParameter(parameter.name)
            default: break
            }
        }
        var joined = request
        if !namesClient {
            joined.append(identifier.parameter("client_id"))
        }
        joined.append(secret.parameter("client_secret"))
        return joined
    }
}
