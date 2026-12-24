extension IETF.RFC.`6749`.Token.Error {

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

extension IETF.RFC.`6749`.Token.Error.Code {

    public static let invalidRequest = Self(__unchecked: "invalid_request")

    public static let invalidClient = Self(__unchecked: "invalid_client")

    public static let invalidGrant = Self(__unchecked: "invalid_grant")

    public static let unauthorizedClient = Self(__unchecked: "unauthorized_client")

    public static let unsupportedGrantType = Self(__unchecked: "unsupported_grant_type")

    public static let invalidScope = Self(__unchecked: "invalid_scope")
}

extension IETF.RFC.`6749`.Token.Error.Code {

    init(refusing error: IETF.RFC.`6749`.Error) {
        self =
            switch error {
            case .unsupportedGrantType: .unsupportedGrantType
            case .invalidParameter("scope", _): .invalidScope
            case .invalidParameter("Authorization", _): .invalidClient

            case .missingParameter, .repeatedParameter, .invalidParameter, .invalidJSON, .notAnObject,
                .multipleAuthentication:
                .invalidRequest
            }
    }
}

extension IETF.RFC.`6749`.Token.Error.Code: CustomStringConvertible {
    public var description: String { rawValue }
}

extension IETF.RFC.`6749`.Token.Error.Code {

    var json: IETF.RFC.`8259`.Value {
        .string(rawValue)
    }
}
