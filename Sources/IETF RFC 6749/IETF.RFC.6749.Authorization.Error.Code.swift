extension IETF.RFC.`6749`.Authorization.Error {

    public struct Code: Hashable, Sendable {

        public let rawValue: String

        public init(_ rawValue: String) throws(IETF.RFC.`6749`.Error) {
            try IETF.RFC.`6749`.Grammar.check(
                rawValue,
                parameter: "error",
                grammar: "NQSCHAR",
                IETF.RFC.`6749`.Grammar.isNQSCHAR
            )
            self.rawValue = rawValue
        }

        init(__unchecked rawValue: String) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`6749`.Authorization.Error.Code {

    public static let invalidRequest = Self(__unchecked: "invalid_request")

    public static let unauthorizedClient = Self(__unchecked: "unauthorized_client")

    public static let accessDenied = Self(__unchecked: "access_denied")

    public static let unsupportedResponseType = Self(__unchecked: "unsupported_response_type")

    public static let invalidScope = Self(__unchecked: "invalid_scope")

    public static let serverError = Self(__unchecked: "server_error")

    public static let temporarilyUnavailable = Self(__unchecked: "temporarily_unavailable")
}

extension IETF.RFC.`6749`.Authorization.Error.Code: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Authorization.Error.Code {

    func parameter(_ name: String) -> IETF.RFC.`6749`.Parameter {
        IETF.RFC.`6749`.Parameter(name: name, value: rawValue)
    }
}
