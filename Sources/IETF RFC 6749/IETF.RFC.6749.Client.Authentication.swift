public import IETF_RFC_9110

extension IETF.RFC.`6749`.Client {

    public enum Authentication: Hashable, Sendable {

        case basic(IETF.RFC.`6749`.Client.Password)

        case body(IETF.RFC.`6749`.Client.Password)

        case other(IETF.RFC.`9110`.Authentication.Scheme)
    }
}

extension IETF.RFC.`6749`.Client.Authentication {

    public init?(authorization: String?, body: String) throws(IETF.RFC.`6749`.Error) {
        let form = try IETF.RFC.`6749`.Form(decoding: body, defined: IETF.RFC.`6749`.Client.Password.names)
        guard let authorization else {
            guard let password = try IETF.RFC.`6749`.Client.Password(body: body) else { return nil }
            self = .body(password)
            return
        }
        guard form.defined["client_secret"] == nil else { throw .multipleAuthentication }
        let scheme = IETF.RFC.`9110`.Authentication.Scheme(String(authorization.prefix { $0 != " " }))
        guard scheme == .basic else {
            self = .other(scheme)
            return
        }
        let password = try Self.password(basic: authorization)
        if let identifier = form.defined["client_id"], identifier != password.identifier.rawValue {
            throw .multipleAuthentication
        }
        self = .basic(password)
    }

    private static func password(
        basic authorization: String
    ) throws(IETF.RFC.`6749`.Error) -> IETF.RFC.`6749`.Client.Password {
        let basic: IETF.RFC.`7617`.Basic
        do throws(IETF.RFC.`7617`.Basic.Error) {
            basic = try IETF.RFC.`7617`.Basic(authorization)
        } catch {
            throw .invalidParameter("Authorization", reason: "\(error)")
        }
        do throws(IETF.RFC.`6749`.Error) {
            return try IETF.RFC.`6749`.Client.Password(basic: basic)
        } catch {
            throw .invalidParameter("Authorization", reason: "\(error)")
        }
    }
}

extension IETF.RFC.`6749`.Client.Authentication {

    public var scheme: IETF.RFC.`9110`.Authentication.Scheme? {
        switch self {
        case .basic: .basic
        case .body: nil
        case .other(let scheme): scheme
        }
    }

    public var password: IETF.RFC.`6749`.Client.Password? {
        switch self {
        case .basic(let password), .body(let password): password
        case .other: nil
        }
    }
}
